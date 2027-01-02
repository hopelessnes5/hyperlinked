# Очередь реконструкции

Здесь хранятся открытые направления. Подтверждённые контракты и адресные статусы — в профильных документах и [`progress/functions.json`](progress/functions.json). История проходов не дублируется.

## Образ и правила

- Целевой образ: `NFSC.exe`, PE x86, base `0x00400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`.
- Воспроизводить наблюдаемое поведение, включая ошибки и порядок побочных эффектов; исправлять только расхождения реконструкции.
- Перед изменением проследить границы функций, callers/callees, detours и потребителей результатов.
- Не отмечать `done` без reviewed C++ реализации. Сборки, механические тесты и запуск игры запрещены текущими инструкциями.

## Активное направление: renderer

### Shadow-map culling

См. подробный разбор в [`RENDER_RECONSTRUCTION_HANDOFF.md`](RENDER_RECONSTRUCTION_HANDOFF.md) и [`HYPERLIB_RENDERER_SCENE.md`](HYPERLIB_RENDERER_SCENE.md).

- REA/Ghidra 12.2 подтвердил тело `0x0071EF30`, необычный перенос `bbox_max.x` в три компонента max, gate `[0x00A652D8]`, ветви по `0x00716060`, вызовы helper-ов и инкремент `[0x00AB0C1C]`.
- `0x00714FD0` изучен целиком. C++ сохраняет native bridge, чтобы не менять x87 операции и float store boundaries.
- Исправлено сопоставление результата `0x00716060`: `0` даёт outside; `1/2` идут в нативную ветку возврата `1`, соответствующую partial на этом C++ caller-е.
- `0x00715F50` остаётся native из-за неустановленных x87 и FP-environment деталей. Поэтому `0x0071EF30` остаётся `partial`, а не `done`.
- Независимое логическое ревью текущего пути завершено: ABI вызова `0x00714FD0`, enum mapping и detour/caller path совпадают с evidence. Не расширять статус из-за статического разбора. Runtime, сборка и binary equivalence не проверены.

### Renderer data flow

Проследить конкретный путь камеры, геометрии или освещения от производителя через состояние сцены/очередь рендера к D3D9-потребителю. Начинать с [`RENDER_CAMERA_LIGHTS.md`](RENDER_CAMERA_LIGHTS.md), [`HYPERLIB_RENDERER_CORE.md`](HYPERLIB_RENDERER_CORE.md) и [`HYPERLIB_RENDERER_SCENE.md`](HYPERLIB_RENDERER_SCENE.md). Разделять установленные поля/вызовы и предположения о владельце или сроке жизни данных.

Открытые связанные вопросы:

- Для Fog не закрыт эквивалент пути shader upload `0x007497F0`; quad lookup зависит от x87 и требует отдельного точного сопоставления.
- Writers Fog override-блока статически не установлены. Отсутствие xrefs не доказывает отсутствие runtime/callback writers.
- Новые адреса сначала классифицировать по телу и callers; не переносить старые группировки как установленную связь.

## Отложено

`slot_pool` и `fast_mem` не входят в текущий renderer-фокус. Возобновлять их по профильным документам и конкретному запросу, не смешивать с renderer-коммитами.

## MW-материалы и динамическая проверка FCW (после bb236fc)

- По локальным клонам `F:\repos\nfsmw` и `F:\repos\nfsmw-2005-re` и установленной MW `O:\NFS MW\speed.exe` (6 029 312 B, SHA-256 `325304a2…`) обновлён [ENGINE_SOURCE_ARCHITECTURE.md](ENGINE_SOURCE_ARCHITECTURE.md): PC-цель `SPEED_EXE_1_3` имеет 34 `NonMatching`-единицы `Game`, `zRender.cpp` в снимке пустой, `ParameterMaps`/`TrackStreamer`/`eStreamingPack` лежат в `zWorld`/`zTrack`/`zEcstasy`, отдельного fog-unit нет; MW-имена и адреса не переносятся на NFSC. Независимое ревью — PASS после уточнения citations (`ses_d2c1f853fffeQ2DSiiBob9m0dp`, модель запрошена `opencode/iceman-free`).
- С явного разрешения пользователя выполнен Frida spawn канонического `O:\Need_for_Speed_-_Carbon\NFSC.exe` (отдельный PID `2680`, без attach к запущенной игре с модами): на входе `_controlfp(0,0)=0x9001f` → PC=24-bit (совпадает со статическим CRT `_controlfp(0x10000,0x30000)`). За короткий старт записей в `[0x00B74D64]`/`A72C*` не зафиксировано; PAGE_GUARD не поставился (`VirtualProtect` false), spawn-процесс завершился после системного исключения, сессия закрыта. PC/RC в точках вызова x87-цепочки и writers override-блока остаются недоказанными; нативный путь сохранён. Впредь перед любым запуском/spawn игры предупреждать пользователя.
- Сборка Hyperlinked, механические тесты и обычный запуск игры не выполнялись.

## Контракты pre_display и eInitFEEnvMapPlat

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичные материалы: `0x0074E350` (`ev_8c039914...`), `0x0070FCF0` (`ev_adc080c0...`); константы `0x009C7950=0.2f`, `0x009EA4B8=0.25f`, `0x009C2EEC=2^32`, `0x009C2478=1.0f`, `0x009D1558="%s_%s"`.
- `0x0074E350` (`renderer::pre_display`) и `0x0070FCF0` (`eInitFEEnvMapPlat`) переведены `unknown → studied` в реестре с контрактами в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативные мосты сохранены. Перенос тел отложен: в `pre_display` — x87 PC и неполная семантика 4 callee плюс no-op `0x0055A740`; в `eInitFEEnvMapPlat` — колбэк `0x0070FC10`, внутренний `0x0055F990` обёртки `0x00560080` и ширина `[0x00AB0734]`.
- Сборка, тесты и игра не проверялись.

## Контракты setup_car_env_map и visual_treatment::update

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичные материалы: `0x007D5C60` (`ev_7b109593...`), `0x007D2470` (`ev_84b4efd0...`).
- `0x007D5C60` (`renderer::setup_car_env_map`) и `0x007D2470` (`visual_treatment::update`) переведены `unknown → studied` в реестре с контрактами в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативные мосты сохранены. Перенос отложен из-за непоименованных vtable/callee, x87/NaN и расхождения части смещений `visual_treatment.hpp` (`+0x78/+0x7C/+0x8C`) с наблюдаемыми полями.
- Сборка, тесты и игра не проверялись.

## Собственное тело model_renderer::render

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичный материал: `0x007D1C40` (`ev_fae7d7f4...`, `0x7D1C40..0x7D1C56`).
- `src/hyperlib/renderer/model_renderer.cpp`: мост `0x007D1C40` заменён собственным телом `__cdecl(view, flags)` с передачей `(view, flags, 1, 1)` в нативный `0x007C45C0` (`CALL` + `ADD ESP,0x10`; `RET`). Статус `unknown → done`, тело `0x007C45C0` не переносилось. Независимое ревью — PASS (`ses_d2bfaa9d7ffe0ctO6E8NqgdQwt`, `opencode/iceman-free`).
- Сборка, тесты и игра не проверялись.

## Контракт particle_renderer::render

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичный материал: `0x0075AA10` (`ev_b0fc2b13...`, `__thiscall(ECX=&emitter::system::instance, view)`, `RET 0x4`, 107 инструкций).
- `0x0075AA10` переведён `unknown → studied` в реестре с контрактом в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативный мост сохранён. Gate: `[0x00A6B8C4]!=0 && [0x00A9E6C8]==0`; два page-hash через `0x00471050`/`0x0055CFD0`, `0x007506E0(this)`, списки `+0xA8/+0xB8/+0xC8` и вызовы `0x00721840/0x00746230/0x0071A540/0x0073AAE0/0x00729300/0x00759E20/0x0073B1A0/0x00754BF0`. Тело не перенесено: семантика gate-глобалов, callee и layout `emitter::system` не установлены.
- Сборка, тесты и игра не проверялись.

## Контракт visual_treatment::final_render

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичный материал: `0x00726AF0` (`ev_1cd1b7be...`, `__thiscall(this, view_id, back_buffer, arg3)`, `RET 0xC`, 785 байт, caller `0x00729770`). Константы прочитаны из PE: `0x009C248C=0.0f`, `0x009C2478=1.0f`, `0x009C27B0=0.1f`, `0x009CD824=0.02f`, строки `0x009E992C="visualtreatment"`, `0x009E9910="visualtreatment_enchanced"`, `0x009E993C="DownScaleForBloom"`.
- `0x00726AF0` переведён `unknown → studied` в реестре с контрактом в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативный мост сохранён. Неперенесённые пробелы: семантика setup/хвостовых callee и vtable-слотов `[0x00B42FE8]+0x44`, развилка `this+0x90` ordered-not-equal и асимметрия x87/NaN в clamp.
- Сборка, тесты и игра не проверялись.

## Контракт rain_renderer::render

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичный материал: `0x00722CB0` (`ev_ddad0c9b...`, `__cdecl`, 1 фактически используемый аргумент, `ADD ESP,0x8C; RET`, 214 инструкций, caller `0x00729770`). Константы прочитаны из PE: `0x009E9444="RAINDROPPC"`, `0x009CA2C4=3.0f`, `0x009E9440=0.12f`, `0x009C2D68=0.25f`, `0x009C2478=1.0f`.
- `0x00722CB0` переведён `unknown → studied` в реестре с контрактом в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативный мост сохранён. Gate `count=*([0x00B4AFFC])==0 → AL=0`; ленивый кэш `[0x00B1F2F4]`, цикл по `on_screen_rain` через `0x007B3C90`, D3D setup/draw/restore, `[0x00AB0BA4]` = effect_raindrop. Неперенесённые пробелы: vtable-слоты/поля, x87-формулы, связь `param_1` с `surface_dst`/`texture_src`.
- Сборка, тесты и игра не проверялись.

## Контракты пары сброса рендера

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичные материалы: `0x00729A90` (`ev_48270035...`, 162 инстр.) и `0x0072B370` (`ev_ddb0df5d...`, 159 инстр.).
- Оба адреса переведены `unknown → studied` в реестре с контрактами в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативный путь сохранён. `0x00729A90` — расчёт caps/quality-глобалов `[0xA653A8..0xA65400]`; `0x0072B370` — полный native reset (двойной `vcall+0x40`, retry и понижение `[0xA65388]`, пост-инициализация и пересоздание query). Custom C++ reset вызывает только `0x00729A90` и не эквивалентен `0x0072B370`. Не закрыты семантика части callee/глобалов и номера vtable-слотов.
- Сборка, тесты и игра не проверялись.

## Контракты rain::update_and_render и streak_renderer::render

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичные материалы: `0x007D8240` (`ev_b058c046...`, 303 инстр., caller `0x0072E5B0`) и `0x0074E540` (`ev_25252cb1...`, 324 инстр., caller `0x0074E9E0`). Константы `0x007D8240` прочитаны из PE: `0x009C2484=720.0f`, `0x009C2938=0.01f`, `0x009EEF14=8.0f`, `0x009EEFC8=0.005f`, `0x009EEEC8=0.05f`, `0x009C2ACC=0.125f`.
- Оба адреса переведены `unknown → studied` в реестре с контрактами в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативные мосты сохранены. `0x007D8240` — апдейт состояния погоды (gate `0x00699F30`, tunnel/overpass, сглаживание road/intensity/cloud, switch `rain_curtain`); прямого вызова `0x00722CB0` нет. `0x0074E540` — рендер полос (gate `alpha_scale`/`current_state`, циклы `iters`/`count>>1`, calc/эмиссия через `0x00698240`/`0x0070E060`/`0x0070F580`/`0x0070F5D0`/`0x0070F610`). Не закрыты семантика глобалов/callee, тип `this+0x14` streak и x87/NaN.
- Сборка, тесты и игра не проверялись.

## Контракт renderer::render_fe

- Образ канонический `O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Первичный материал: `0x00730CB0` (`ev_3c714ad9...`, `__cdecl void()`, `RET`, 399 инструкций, caller `0x007311B0`).
- `0x00730CB0` переведён `unknown → studied` в реестре с контрактом в [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md); нативный мост сохранён. Ветки по `[0x00AB0BF0]` и `0x007300D0(...)==0x188`; FE-pass'ы `[0x00B42FD4/8/EC]`, матрицы `[0x00B4AF10]`/`0x007498F0`, restore render-state и `[0x00AB0B80]+0x90=0`. Не закрыты vtable-слоты и семантика callee/глобалов; value_flow в REA был усечён по лимиту операций.
- Сборка, тесты и игра не проверялись.
