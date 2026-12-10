# Шейдеры и загрузка эффектов в Need for Speed: Carbon

Это исследовательская заметка по `NFSC.exe` и исходникам Hyperlinked. Она описывает хранение, загрузку и привязку шейдеров, а не поддерживаемый API. Исследованный EXE: SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Адреса абсолютные для 32-битного процесса; сборка и игровые проверки не выполнялись.

## Хранение

Шейдеры лежат в PE-ресурсах самого `NFSC.exe`: каталог типа `10` (RCData) с 30 именованными записями `IDI_*_FX`. Те же файлы распакованы в `O:\Need_for_Speed_-_Carbon\RCData`; ресурсный каталог подтверждается через `inspect_pe_resources`.

Формат файлов — скомпилированный эффект D3DX9 (FXO): первый dword `0xFEFF0901`, далее таблицы параметров/техник и встроенные блоки шейдерного байткода вида `[uint32 length][D3D9 token stream]`. Поток начинается с version-токена (`vs_1_1`, `ps_2_0`, `vs_3_0`, …) и заканчивается `END` (`0x0000FFFF`). Проверенный пример: в `IDI_WORLD_FX` блок длиной `0x1BC` — `ps_1_1`, END ровно в конце блока.

## Таблица шейдеров

`shader_lib::inputs_` (`0xA64008`, `array<effect::input, shader_type::count>`, размер элемента `0x90`) задаёт по одному описанию на тип шейдера:

| Поле | Смещение | Значение для `WorldShader` |
|---|---|---:|
| `effect_name` | +0x00 | `"WorldShader"` |
| `channels[0x10]` | +0x04 | `float3 position`, `float3 normal`, `color color`, `float2 uv` |
| `filename` | +0x84 | `fx\world.efx` |
| `resource` | +0x88 | `IDI_WORLD_FX` |
| `unknown` | +0x8C | `0` |

Порядок записей совпадает с `shader_type` в `effect.hpp` (0..28): `WorldShader → IDI_WORLD_FX`, `WorldReflectShader → IDI_WORLDREFLECT_FX`, …, `GHOSTCAR → IDI_GHOSTCAR_FX`. Ресурс `IDI_SHADOW_CG_FX` в таблицу не входит. Массив объектов эффектов — `effects_` по `0xB1F660`.

## Загрузка

Основной путь (оригинал `FUN_0072B660`):

```c
D3DXCreateEffectFromResourceA(
    directx::device(),                 // 0x00AB0ABC
    0,                                 // hSrcModule: текущий EXE
    inputs_[shader_type].resource,     // например IDI_WORLD_FX
    nullptr, nullptr, 0u,
    shader_lib::effect_pool,           // 0x00AB0B84
    &effect,                           // this + 0x44
    &errors);
```

Перед созданием старый эффект освобождается через его vtable. Вызовы:
- `FUN_0072F030` — инициализация эффекта: строит `IDirect3DVertexDeclaration9` из `channels`, вычисляет stride, создаёт эффект, затем обходит его параметры (`GetParameter`/`GetParameterDesc`) и раскладывает handle'ы по типам (`FUN_0072AEA0`).
- `FUN_0073E740` — перезагрузка/переподключение всех 29 эффектов (например, после потери устройства): создаёт отсутствующие эффекты, вызывает `OnResetDevice`/`OnLostDevice` и заново привязывает параметры.

Пул эффектов создаётся один раз через `D3DXCreateEffectPool` и общий для всех шейдеров.

## Модель эффекта

Эффект D3DX9 состоит из **техник** (techniques) и **проходов** (passes). При инициализации проект и оригинал:
- перебирают техники и проверяют их `ValidateTechnique`;
- читают аннотацию техники `shader` — это уровень детализации (0..3) для выбора под возможности GPU;
- отдельно обрабатывают технику с именем `lowlod`;
- первую валидную технику считают основной.

Параметры эффекта бывают нескольких видов:
- матрицы преобразований: `WorldViewProj`, `cmWorldView`, `cmWorldMat`, `cmWorldMatTranspose`, `LocalWorld`, `cmLocalPositionMatrix`;
- цвета и скаляры: `cvFogColour`, `cvFogValue`, `cfFogEnable`, `cfMipMapBias`, `cvVertexPowerBrightness`, `cvTextureOffset`;
- сэмплеры и текстуры: `DIFFUSEMAP_SAMPLER/TEXTURE`, `HEADLIGHT_*`, `MISCMAP*`;
- освещение: `cavHarmonicCoeff`, `cmLocalColourMatrix`, `cmLocalDirectionMatrix`;
- фары: `cavWorldHeadlightPosition/Direction/UpDirection`.

Проект уже реконструирует значительную часть привязки в `src/hyperlib/renderer/effect.cpp`: `set_transforms`, `handle_material_data`, `set_light_context`, `set_texture_maps`, индексация параметров через `parameter_type` и таблицу `effect_param_list` (`0xB43150`).

## Что делают шейдеры

Один FXO содержит не один шейдер, а набор пермутаций под разные профили и возможности видеокарты; движок выбирает подходящую технику. Из 30 эффектов извлечено 196 шейдерных блоков (в двух самых маленьких эффектах блоки не обнаружены). Распределение профилей при извлечении: `vs_1_1` 68, `ps_2_0` 51, `ps_1_1` 33, `vs_2_0` 16, `vs_3_0` 14, `ps_3_0` 14.

Пример `IDI_WORLD_FX` (дизассемблер D3D9):
- `vs_3_0`: позиция через `dp4` с `WorldViewProj`, цвет через `log`/`pow` (яркость), туман, смещение текстурных координат;
- `ps_3_0`: выборка диффузной текстуры `texldb`, вклад фар (`cavWorldHeadlight*`), туман, `pow`.

Частичные исходники на HLSL сохранились в игре: `O:\Need_for_Speed_-_Carbon\FX\car.fx`, `carnormalmap.fx`, `UCAP.FX`.

## Извлечение и дизассемблирование

Локальный инструмент `rea-temp/shader_tools/extract_shaders.py` (не входит в git) сканирует FXO на пары `[length][version]`, проверяет END-токен, извлекает блоки и дизассемблирует их через `d3dcompiler_47!D3DDisassemble`. Результат: `rea-temp/shaders/<effect>/NN_<profile>.asm` и `manifest.json`.

Исследовательские HLSL-файлы всех 30 эффектов уже находятся в [shaders/nfsc](../shaders/nfsc). Они получены с помощью HlslDecompiler и затем частично переработаны; происхождение и ограничения описаны в [shaders/README.md](../shaders/README.md). Наличие декомпилятора в текущем окружении не предполагается.

## Ограничения

- В декомпилированных FX видны техники, проходы и соответствующие профили; отдельная таблица, связывающая каждый извлечённый байткодовый блок с точным смещением и именем техники, не установлена для всех блоков.
- Соответствие параметров эффекта регистрам установлено дизассемблером для конкретных шейдеров, но не для всех 196 блоков.
- Поведение подтверждено только статическим анализом; в игре не проверялось.
