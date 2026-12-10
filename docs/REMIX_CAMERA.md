# Передача камеры NFS Carbon в RTX Remix

Исследовательская заметка по реконструкции `hyperlinked` и статическому анализу `NFSC.exe` (SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`). Адреса абсолютные для 32-битного процесса. Сборки, тесты и проверка в игре **не выполнялись**; утверждения ниже разделены на подтверждённые статически и гипотезы. Репозитории NFSC Remix в этой работе не изменялись.

## Краткий ответ

Камера в движке хранится в `view::instance` и `render_view` как матрицы view/projection, позиция и FOV. Доступность этих данных для Remix зависит от того, как они передаются в состояние D3D9.

Когда `effect::active_` истинно (обычный шейдерный путь), нативный `eEffect::SetTransforms` **не вызывает** `IDirect3DDevice9::SetTransform(D3DTS_VIEW/PROJECTION)`. Матрицы уходят в D3DX-эффект через `ID3DXEffect::SetMatrix`, в том числе в виде **комбинированных** матриц (`WorldViewProj`, `cmWorldView`). RTX Remix для D3D9 определяет камеру по состоянию `SetTransform`, которое в этом пути не обновляется: оно может быть начальным или сохранённым от предыдущего прохода. Его фактическое значение и причина проблем с камерой требуют проверки в игре. Нативный флаг `active_` выставляется по аннотации `shader` первой валидной техники: техника `shader = 0` оставляет его нулевым и включает `SetTransform`-ветку. Переход же с `shader = 3` на `1`/`2` флаг не меняет, поэтому само по себе «понижение ниже SM3» объясняет появление камеры лишь гипотетически (см. §5 и «Неподтверждённое»).

## 1. Где в движке живёт камера

| Данные | Адрес / представление | Источник |
|---|---|---|
| Активные виды, указатель `camera`, `pinfo`, `active` | `0x00B4AF10`, `view::instance[view_id::count]`, элемент `0x80` | [view.hpp](../src/hyperlib/renderer/view.hpp#L98), [view.cpp](../src/hyperlib/renderer/view.cpp) |
| Матрицы вида | `0x00B1A780`, `view::platform_info[view_id::count]`, элемент `0x1A0`: `view_matrix`, `projection_matrix`, `view_projection_matrix`, `non_jittered_*`, 6 плоскостей | [view.hpp](../src/hyperlib/renderer/view.hpp#L31) |
| Копия для рендера | `0x00B47A90`, `render_view[view_id::count]`, элемент `0x1E0`: `has_camera`, `camera_position`, `camera_forward/up`, `view_matrix`, `projection_matrix`, `view_projection_matrix` | [targets.hpp](../src/hyperlib/renderer/targets.hpp#L603), [targets.cpp](../src/hyperlib/renderer/targets.cpp#L664) |

`render_view::update` копирует матрицы из `pinfo`, а позицию/направления — из `camera::current_key`, и выставляет `has_camera = false`, если камеры нет; при отсутствии `pinfo` матрицы **не перезаписываются** ([targets.cpp:664](../src/hyperlib/renderer/targets.cpp#L664)). Порядок кадра: `renderer::update_view_instances` → `update_render_views` → проверка reset → рендер мира ([renderer.cpp:126](../src/hyperlib/renderer/renderer.cpp#L126), [renderer.cpp:139](../src/hyperlib/renderer/renderer.cpp#L139), [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md)). Это конкретная реализация, а не гарантия синхронной точки snapshot'а.

FOV хранится как `uint16_t` — доля полного оборота; перед тангенсом берётся целочисленная половина ([view.hpp:86](../src/hyperlib/renderer/view.hpp#L86), [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md)). Проекция учитывает render target и особые коэффициенты player/reflection; её `m22` отрицательна ([view.cpp](../src/hyperlib/renderer/view.cpp)).

## 2. Нативный шейдерный путь не публикует камеру в D3D9

Реконструкция `effect::set_transforms` ([effect.cpp:202](../src/hyperlib/renderer/effect.cpp#L202)):

- `SetTransform(D3DTS_VIEW)` и `SetTransform(D3DTS_PROJECTION)` вызываются **только в ветке `!this->active_`** (строки 214–218 и 222–226);
- при `active_` вызывается `SetMatrix` для `WorldViewProj = local_to_world * view_projection_matrix` (строка 272), `cmWorldView = local_to_world * view_matrix` (261), `cmWorldMat` (264) и `cmWorldMatTranspose` (252);
- `SetTransform(D3DTS_WORLDMATRIX(0))` также только в неактивной ветке (276);
- `cvLocalEyePos` — это не мировая позиция камеры, а камера, transform'ованная в локальное пространство объекта через `invert_transform(local_to_world)` (279–292).

Тот же код подтверждён в бинарнике. Ghidra `FUN_0071e660` (`0x0071E660`), evidence `ev_0147bf2a7f844393368f19ce87869cfa2c1a1c8493e6b2f36c061f4eb9a130c2`:

- `0x71e6e8` читает `byte [ESI+0x40]`; при нуле `0x71e6fe` и `0x71e70f` вызывают vtable `+0xb0` с аргументами `2` (VIEW) и `3` (PROJECTION);
- `0x71e82a–0x71e83f` при том же нулевом флаге вызывает `SetTransform(0x100)` (WORLD);
- в активной ветке `0x71e847–0x71e86f` идёт `D3DXMatrixMultiply` и `vtable+0x98` (`ID3DXEffect::SetMatrix`) на handle `[ESI+0x1588]`;
- остальные матрицы тоже идут через `vtable+0x98`: `0x71e7d4`, `0x71e80c`, `0x71e824`.

В реконструкции `SetTransform(D3DTS_VIEW/PROJECTION)` остаётся только в ветке `!active_`. Detour `detour_e_effect_set_transforms` ([effect.cpp патча:80](../src/hyperlinked/patches/renderer/effect.cpp#L80)) вызывает реконструированную функцию, а `effect_patches::init()` ставит на неё `hook::jump(0x0071E660, ...)` ([effect.cpp патча:752](../src/hyperlinked/patches/renderer/effect.cpp#L752)); её обработка cache-hit активного эффекта дополнительно обновляет `WorldViewProj`. В реконструкции cache miss определяется изменением адреса эффекта, матрицы или `view.id`; состояние хранится в полях `last_submitted_*` ([effect.hpp:600](../src/hyperlib/renderer/effect.hpp#L600)). Ранний участок native `0x0071E660`, который нужен для подтверждения оригинального ключа, в доступной Ghidra-записи отсутствует, поэтому состав нативного ключа и возможное расхождение с ним здесь не установлены.

`world_renderer::render_internal` выбирает `use_nonjittered` по `base_texture_info->bias_level` ([world_renderer.cpp:47](../src/hyperlib/renderer/world_renderer.cpp#L47)), а этот флаг отсутствует в ключе кэша реконструкции. Поэтому при cache-hit активного shader-effect с параметром `WorldViewProj` реконструкция заново вычисляет и отправляет только эту матрицу для текущего флага; остальные transform-параметры и fixed-function ветвь остаются пропущенными. Сам ключ не меняется; меняется обработка cache-hit. Достаточных Ghidra-данных о нативном ключе нет, поэтому намеренное расхождение с оригиналом утверждать нельзя. Ветка добавляет умножение матриц и вызов `SetMatrix(WorldViewProj)` на каждый cache-hit активного shader-effect, у которого есть такой параметр; изменения применяются обычным последующим `CommitChanges` при отрисовке. Исправление не проверялось в игре.

**Вывод:** в нормальном шейдерном пути игра вообще не задаёт D3D9 view/projection transform. В реконструкции нет другого места с `SetTransform(D3DTS_VIEW/PROJECTION)` — поиск по `src/` даёт только перечисленные выше строки `effect.cpp`.

## 3. Что именно уходит в шейдеры

`effect::set_transforms` отправляет только комбинированные матрицы. В таблице параметров эффекта есть `WorldView` ([effect.hpp:271](../src/hyperlib/renderer/effect.hpp#L271), [effect.hpp:751](../src/hyperlib/renderer/effect.hpp#L751)), но реконструкция нигде его не записывает: `set_transforms` использует `WorldViewProj` ([effect.hpp:752](../src/hyperlib/renderer/effect.hpp#L752)), `cmWorldView`, `cmWorldMat`, `cmWorldMatTranspose`. Отдельного параметра `cmWorldViewProj` в таблице нет; это имя присутствует только в декомпилированных FX. В декомпилированных FX соответствующие объявления есть (`shared float4x4 WorldViewProj;`, `shared float4x4 cmWorldView : REG_cmWorldView;`, `float4x4 cmWorldViewProj : REG_cmWorldViewProj;`), но отдельной view-матрицы или projection-матрицы в них нет.

Следовательно, даже перехватывая константы вершинного шейдера, внешний инструмент получает:
- `WorldViewProj = world · view · proj` — комбинацию трёх матриц;
- `cmWorldView = world · view` — комбинацию двух;
- `cmWorldMat = world`.

Чтобы получить `view` и `projection` по отдельности, нужно знать `world` и уметь разложить произведение, а также знать, какие регионы констант соответствуют какому параметру. Универсальный анализатор Remix такого отображения не имеет.

## 4. Что именно требует RTX Remix

Проверено по исходникам `dxvk-remix` (main@bdd005db9c476c55808e76468d03baf8cf16f279):

- За каждый draw `D3D9Rtx::processRenderState()` берёт камеру напрямую из D3D9-состояния устройства — независимо от того, включены ли шейдеры (`src/d3d9/d3d9_rtx.cpp:394-408`): `worldToView = d3d9State().transforms[GetTransformIndex(D3DTS_VIEW)]`, `viewToProjection = d3d9State().transforms[GetTransformIndex(D3DTS_PROJECTION)]`. Опции `rtx.useVertexCapture` / `rtx.useWorldMatricesForShaders` влияют только на `objectToWorld`, **никогда** на view/projection.
- Если игра не вызывала `SetTransform`, в массиве состояний остаётся identity (`Matrix4()` по умолчанию — identity, `src/util/util_matrix.h:37-43`); `CameraManager::processCameraData()` имеет ранний выход `if (isIdentityExact(viewToProjection)) return Sky/Unknown` (`src/dxvk/rtx_render/rtx_camera_manager.cpp:48-52`), после чего `RtCamera::update()` не вызывается. Валидность камеры — `m_frameLastTouched == frameIdx`, то есть проверяется **каждый кадр**.
- Дальше идут проверки `decomposeProjection`, отклонение `|shearX| > 0.01` или `fov < 0.001`, и только затем `CameraType::Main` (`rtx_camera_manager.cpp:54-155`). В present-пути получаем `isCameraValid = false` и сообщение «Trying to raytrace but not detecting a valid camera» (`src/dxvk/rtx_render/rtx_context.cpp:540,579-581`).
- Vertex capture **не заменяет** камеру: он инъецирует код в вершинный шейдер только для захвата атрибутов вершины и затем сам берёт `inverse(viewToProjection)`, `inverse(worldToView)` из того же D3D9-состояния (`d3d9_rtx.cpp:171-250`). Документация опции прямо говорит: «useful for games using simple vertex shaders, that still also set the fixed function transform matrices». Без capture shader-вызовы просто пропускаются (`d3d9_rtx.cpp:490-493`).
- Подтверждение со стороны сообщества: `camera-proxy` — «many modern DX9 games use programmable vertex shaders and never call fixed-function `SetTransform()`, but RTX Remix depends on these transform states for scene reconstruction»; решение — кэшировать матрицы из констант и **испускать `SetTransform()` перед каждым draw** ([camera-proxy](https://github.com/RemixProjGroup/camera-proxy)). Аналогично [shim для Saints Row: The Third](https://github.com/PurrsianMilkman/Saints-Row-The-Third-RTX-REMIX-compatibility-mod): «It never calls `SetTransform`, so RTX Remix has no camera».

Одна из гипотез для NFS Carbon: если на рассматриваемом draw projection в D3D9-состоянии остаётся identity, Remix отклоняет такую камеру. Однако пропуск записи при `active_` не доказывает identity: может сохраняться матрица предыдущего fixed-function прохода, в том числе для другого вида. Фактическое состояние необходимо установить трассировкой. Проверка identity относится к `viewToProjection`; при пригодной projection и identity view этот конкретный критерий не отвергнет камеру, хотя положение камеры будет неверным.

## 5. Где здесь SM3

Техники в FX помечаются аннотацией `shader` (уровень детализации 0..3), и `effect::initialize` отбирает техники с `shader <= max_detail`, где `max_detail = 3` по умолчанию. Для NVIDIA с `PixelShaderVersion < ps_3_0` и DeviceId вне диапазона 816–820 `max_detail` принудительно снижается до 1 ([effect.cpp:493](../src/hyperlib/renderer/effect.cpp#L493)). `options::shader_detail` (`0x00A63E60`) затем перераспределяет техники через `recompute_techniques_by_detail` ([effect.cpp:716](../src/hyperlib/renderer/effect.cpp#L716), [effect.cpp:1954](../src/hyperlib/renderer/effect.cpp#L1954), [options.hpp:20](../src/hyperlib/options.hpp#L20)). Со стороны Remix существуют `d3d9.shaderModel` / `d3d9.psShaderModel` / `d3d9.vsShaderModel`, которые меняют сообщаемые устройством capability-ы; комментарий в исходнике прямо называет цель: «allow customising versions of pixel and vertex shaders individually so people can activate fixed function geometry while maintaining pixel shader support» (`dxvk-remix/src/d3d9/d3d9_options.h:60-67`, `d3d9_adapter.cpp:541-553`).

В `IDI_WORLD_FX.fx` это выглядит так ([IDI_WORLD_FX.fx:369](../shaders/nfsc/IDI_WORLD_FX.fx#L369)):

| Техника | `shader` | Вершинный / пиксельный профиль |
|---|---:|---|
| `world` | 3 | `vs_3_0` / `ps_3_0` |
| `world` | 2 | `vs_2_0` / `ps_2_0` (плюс `FogEnable`, `FogColor`) |
| `lowlod` | 2 | `vs_1_1` / `ps_2_0` |
| `world_1_1` | 1 | `vs_1_1` / `ps_1_1` (плюс `FogEnable`, `FogColor`, `ColorWriteEnable`, `ZFunc`, `CullMode`, `TextureTransformFlags[1]`) |

Проверка всех 30 FX показала:

- отдельной матрицы `View` или `Projection` не объявляется и не используется ни в одном эффекте; есть только `WorldViewProj`, `cmWorldViewProj`, `cmWorldView`, `cmWorldMat`/`cmWorldMatTranspose`, `cvLocalEyePos`, world-space массивы фар и (только в `IDI_PARTICLES_FX.fx`) `cmPrevWorldViewProj`;
- техники с `shader = 0` и `NULL` VS/PS существуют в пяти эффектах: `IDI_FE_MASK_FX.fx:114`, `IDI_SHADOW_CG_FX.fx:95`, `IDI_WORLDMIN_FX.fx:25`, `IDI_WORLDNORMALMAPNOFOG_FX.fx:26`, `IDI_WORLDPRELIT_FX.fx:96`;
- младшие профили несут fixed-function render states (fog, cull, color write, `ZFunc`, `TextureTransformFlags`), которых нет в SM3-проходе; в `IDI_WORLD_FX` SM3 использует `tex2Dbias`, а `IDI_WORLDREFLECT_FX` — `ddx/ddy` с фиксированным циклом. Динамическая индексация констант используется для skinning: в [IDI_WORLDBONE_FX](../shaders/nfsc/IDI_WORLDBONE_FX.fx#L133) и [IDI_UCAP_FX](../shaders/nfsc/IDI_UCAP_FX.fx#L126) `camBlendMatrices` индексируется по данным вершины; относительная адресация подтверждена разбором `vs_3_0` первого эффекта;
- в `IDI_WORLDREFLECT_FX.fx:447` техника `lowlod` с `shader = 2` компилируется в `vs_3_0/ps_3_0`, то есть аннотация профиля и фактический shader model совпадают не всегда.

### Как вычисляется `active_`

Нативный `FUN_0072f030` (`0x0072F030`, evidence `ev_f6ec73e2ca17179695d2a491d69f1af6bc825e6c5d1b0e948997ccd3be2d3a72`) во втором цикле выбора техники:

- `0x72f332` обнуляет `[ESP+0x14]`;
- `0x72f326–0x72f348` ищет аннотацию `"shader"` и через `GetInt` (vtable `+0x6c`) записывает её значение в `[ESP+0x14]`;
- `0x72f352` проверяет технику через `ValidateTechnique` (vtable `+0xf0`);
- `0x72f367–0x72f373`: `MOV EAX,[ESP+0x14]; TEST EAX,EAX; SETG DL; MOV [EDI+0x40],DL` — состояние `active_` равно `аннотация shader > 0` (знаковая проверка), и только для первой валидной техники, после чего цикл прерывается.

Если аннотации нет или она равна нулю, `[ESP+0x14]` остаётся нулём и `active_ == false`, хотя эффект создан. Конструктор `FUN_0072fd30` очищает флаг в `0x72fdc9`. Других записей `[+0x40]` в исследованных функциях эффекта нет; `0x0072B660` (пересоздание эффекта), `0x0073E740` (перезагрузка) и `0x00730250` (пересчёт техник) флаг не трогают. Полный поиск вызовов vtable `+0xb0` с `push 2`/`push 3` по образу подтвердил: **единственная Ghidra-определённая функция, вызывающая `SetTransform(D3DTS_VIEW/PROJECTION)` — `0x0071E660`** (две пары вызовов: `0x71e6fe`/`0x71e70f` и `0x71e747`/`0x71e758`; неопределённый кластер `0x70fea6` с `push 3` не является доказанной точкой вызова).

Это опровергает прежнюю формулировку реконструкции `active_ = (effect_ != nullptr)`: в оригинале флаг означает **«первая валидная техника имеет shader > 0»**, а не «эффект загружен». Текущая реконструкция использует то же условие ([effect.cpp](../src/hyperlib/renderer/effect.cpp#L545)). Если первая валидная техника имеет `shader = 0`, нативный движок и реконструкция выбирают fixed-function ветку `SetTransform`. Поэтому «понижение шейдеров ниже SM3» может давать камеру именно через `shader = 0` или через полное отсутствие эффекта; простой переход с `shader = 3` на `shader = 1`/`2` сам по себе флаг не меняет. Изменение capability-ов Remix (`d3d9.shaderModel` / `vsShaderModel`, см. выше) — правдоподобный триггер, но для NFS Carbon он остаётся **гипотезой**. Vertex capture как источник камеры исключён: он потребляет те же state-матрицы.

## 6. Неподтверждённое

- Нет логов Remix/моста и USD-снимков, поэтому неизвестно, какой именно вызов меняется при понижении шейдеров. Это проверяется трассировкой `IDirect3DDevice9::GetDeviceCaps`, `SetTransform`, `MultiplyTransform` и `SetVertexShaderConstantF` в первых кадрах при разных `d3d9.*ShaderModel`: появление валидной камеры должно совпадать с не-identity записью `D3DTS_PROJECTION`. Соответствующие строки лога Remix — `[RTX] CameraManager: rejected an invalid camera` и `Trying to raytrace but not detecting a valid camera`.
- Не доказано, что камера, видимая Remix в «пониженном» режиме, совпадает с `view::instance::views[player1]` по матрице и FOV.
- Не проверено, остаются ли `has_camera`/`pinfo` актуальными в момент публикации (см. предупреждения в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md)).
- Полный перечень vtable `+0xb0` с `push 2`/`push 3` проверен: помимо `0x0071E660`, кандидатом остаётся только неопределённый Ghidra-участок `0x70fea6`; его природа не установлена.
- Никакие сборки, одиночные тесты и игровые проверки не проводились.

## 7. Точки исправления в hyperlinked

1. **Восстановить нативную семантику `active_`** в `effect::initialize`: брать аннотацию `shader` первой валидной техники и выставлять флаг в `annotation > 0`. Это возвращает fixed-function ветку `SetTransform` для техник `shader = 0` без изменения ABI и без новых вызовов. Соответствующая правка внесена в `src/hyperlib/renderer/effect.cpp` вместе с этим документом.
2. **Прямая публикация камеры** (если нужно, чтобы Remix видел её и при SM3): в уже перехваченном `0x0071E660` publish view/projection из `render_view::views[view.id]` через `SetTransform` в обеих ветках, сохранив загрузку через `SetMatrix`. Либо один раз за кадр после `renderer::update_render_views`, выбрав активный player view. Это меняет поведение в игре и требует отдельной проверки ABI, порядка вызовов и реакции Remix на повторные `SetTransform` при нескольких проходах (player1/reflection/headlight/envmap). Такое изменение этим документом не вносится.
