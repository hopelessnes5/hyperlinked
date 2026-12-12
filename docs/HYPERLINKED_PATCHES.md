# Слой патчей Hyperlinked и Hyperconsole

Это исследовательская заметка по исходникам `src/hyperlinked` и `src/hyperconsole`. Она описывает, как устроен слой патчей, а не поддерживаемый API. Адреса ниже абсолютные для 32-битного процесса, какими они записаны в проекте; их применимость к конкретному `NFSC.exe`, базовому адресу и модификациям нужно проверять отдельно. Сборка и игровые проверки при подготовке документа не выполнялись. Утверждения взяты из исходников; там, где исходники не устанавливают факт, он помечен как unknown.

Контекст рендера, камеры и освещения вынесен в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md), устройство шейдеров и загрузки эффектов — в [SHADERS.md](SHADERS.md).

## Назначение слоя патчей

`hyperlinked` — это DLL, внедряемая в процесс игры. `DllMain` при `DLL_PROCESS_ATTACH` вычисляет адрес точки входа загруженного модуля и сравнивает его с `MAIN_ENTRY_POINT = 0x0087E926`; при несовпадении показывается `MessageBoxA` с текстом `This .exe is not supported!` и возвращается `FALSE` ([dllmain.cpp](../src/hyperlinked/dllmain.cpp)). При совпадении вызывается `hyper::patches::init()`; в `_DEBUG` дополнительно инициализируется логирование и запускаются тесты.

`patches::init()` последовательно вызывает группы патчей ([patches.cpp](../src/hyperlinked/patches.cpp)): `generic_patches`, `memory_patches`, затем закомментированный `loader_patches`, `scenery_patches`, `texture_patches`, `world_anim_patches`, `camera_patches`, `culling_patches`, `directx_patches`, `effect_patches`, `flare_renderer_patches`, `light_renderer_patches`, `renderer_patches`, `view_patches`, `world_renderer_patches`, `section_patches`, `streamer_patches`, `collision_patches`, `world_patches`.

Слой использует несколько механизмов.

- **detour-подмена**: `hook::jump(адрес, &detour)` ставит переход на собственную реализацию. Почти все такие detour'ы объявлены `__declspec(naked)` и написаны на инлайн-ассемблере; они сохраняют регистры, повторно кладут аргументы в стек и делают `retn`/`retn N`, то есть возвращаются сразу вызывающему, а не в оригинальную функцию.
- **Замена вызова**: `hook::call` устанавливает вызов C++ функции. Патч `0x007CCADF` подключает обновление автомобильного света при совпадении пяти байтов исходной инструкции. Возврат продолжается по `0x007CCAE4`; проверка инструкции сама по себе не устанавливает совместимость EXE.
- **прямая правка памяти**: `hook::set<T>(адрес, значение)` и `hook::nop(адрес, длина)` меняют конкретные инструкции, константы или указатели в образе игры.

`hyperconsole` не является частью слоя внедрения: это отдельная консольная программа с `main()`, которая разбирает user-mode minidump и печатает содержимое пулов памяти ([main.cpp](../src/hyperconsole/main.cpp)).

## Карта файлов

| Файл | Роль | Перехваченные адреса/функции |
|---|---|---|
| [dllmain.cpp](../src/hyperlinked/dllmain.cpp) | точка входа DLL; проверка `MAIN_ENTRY_POINT`, запуск патчей и тестов | точка входа `0x0087E926` (сравнение) |
| [framework.h](../src/hyperlinked/framework.h) | пустой заголовок (0 байт) | нет |
| [patches.cpp](../src/hyperlinked/patches.cpp) | агрегатор `patches::init()`; порядок инициализации групп | нет собственных адресов |
| [patches.hpp](../src/hyperlinked/patches.hpp) | объявление `patches::init()` | нет |
| [tests.cpp](../src/hyperlinked/tests.cpp) | отладочные правки значений | `hook::set` `0x00B74D20` (Always Raining), `0x0061817C` (Silverton Barriers); `0x007D5246` закомментирован (HotPosition Load Blocking) |
| [tests.hpp](../src/hyperlinked/tests.hpp) | объявление `tests::init()` | нет |
| [loader.cpp](../src/hyperlinked/patches/assets/loader.cpp) | naked-detour'ы загрузчика чанков | `EndianSwapChunksIfNeeded` `0x006AD870`, `LoadTempPermChunks` `0x006ADBC0` |
| [loader.hpp](../src/hyperlinked/patches/assets/loader.hpp) | объявление `loader_patches::init()` | нет |
| [scenery.cpp](../src/hyperlinked/patches/assets/scenery.cpp) | detour'ы scenery-групп и override-информации | 11 функций: `SceneryOverrideInfo::SetExcludeFlags` `0x0079F250`, `AssignOverrides` `0x0079F150`, `SceneryGroup::EnableRendering` `0x007A2D50`, `DisableRendering` `0x007A2DD0`, `EnableSceneryGroup` `0x007A2E30`, `DisableSceneryGroup` `0x007A2E90`, `FindSceneryGroup` `0x0079F610`, `LoaderSceneryGroup` `0x0079F540`, `UnloaderSceneryGroup` `0x0079F5A0`, `LoaderScenery` `0x007A73F0`, `UnloaderScenery` `0x007A6050` |
| [scenery.hpp](../src/hyperlinked/patches/assets/scenery.hpp) | объявление `scenery_patches::init()` | нет |
| [textures.cpp](../src/hyperlinked/patches/assets/textures.cpp) | detour инициализации render state текстуры | `RenderState::Init` `0x0073B9E0` |
| [textures.hpp](../src/hyperlinked/patches/assets/textures.hpp) | объявление `texture_patches::init()` | нет |
| [world_anim.cpp](../src/hyperlinked/patches/assets/world_anim.cpp) | detour'ы загрузчика и выгрузчика world-анимаций | `WorldAnimLoader` `0x0045C7F0`, `WorldAnimUnloader` `0x0045DD00` |
| [world_anim.hpp](../src/hyperlinked/patches/assets/world_anim.hpp) | объявление `world_anim_patches::init()` | нет |
| [memory.cpp](../src/hyperlinked/patches/memory/memory.cpp) | замена подсистемы памяти и slot pool; 47 detour'ов | в том числе `bMemoryInit` `0x004769E0`, `bMemoryClose` `0x00476A30`, `bInitMemoryPool` `0x00476970`, `bCloseMemoryPool` `0x004769C0`, `bMemoryCreatePersistentPool` `0x00477AA0`, `bMalloc` `0x00477230`, `bFree` `0x00476D70`, `bWareMalloc` `0x00476B20`, `SlotPool::*` `0x0046F400`–`0x004778B0`, `SlotPoolManager::*` `0x00477540`/`0x00477860`/`0x004778B0`, `CarLoader::SetMemoryPoolSize` `0x007E49A5`, `TrackStreamer::InitMemoryPool` `0x007A42E0`, `RenderPlat::Frame::Render` `0x007314CF` |
| [memory.hpp](../src/hyperlinked/patches/memory/memory.hpp) | объявление `memory_patches::init()` | нет |
| [camera.cpp](../src/hyperlinked/patches/renderer/camera.cpp) | detour установки матрицы камеры | `Camera::SetCameraMatrix` `0x004822F0` |
| [camera.hpp](../src/hyperlinked/patches/renderer/camera.hpp) | объявление `camera_patches::init()` | нет |
| [culling.cpp](../src/hyperlinked/patches/renderer/culling.cpp) | detour'ы отсечения мира и scenery | `SetupWorldCulling` `0x007103C0`, `GrandSceneryCullInfo::StuffScenery` `0x0079AFA0` |
| [culling.hpp](../src/hyperlinked/patches/renderer/culling.hpp) | объявление `culling_patches::init()` | нет |
| [directx.cpp](../src/hyperlinked/patches/renderer/directx.cpp) | detour'ы параметров Present и сброса состояний | `CreateD3DPresentParameters` `0x00710100`, `ResetAllRenderingStates` `0x0071BED0` |
| [directx.hpp](../src/hyperlinked/patches/renderer/directx.hpp) | объявление `directx_patches::init()` | нет |
| [effect.cpp](../src/hyperlinked/patches/renderer/effect.cpp) | 21 detour эффектов `eEffect` и `ShaderLib`; типизированный помощник `set_current_pass_internal` | `eEffect::~eEffect` `0x0072C220`, `HandleMaterialData` `0x0071E030`, `SetTransforms` `0x0071E660`, `DrawFullScreenQuad` `0x0071E9B0`, `Start` `0x00749790`, `Initialize` `0x0072F030`, `ConnectParameters` `0x0072B5F0`, `ResetFilterParams` `0x00713EE0`, `LoadEffectFromBuffer` `0x0072B660`, `RecomputeTechniquesByDetail` `0x00730250`, `SetCurrentPass` `0x00723600`, `SetPCABlendData` `0x0071E540`, `SetBlendMatrices` `0x00714CC0`, `SetLightContext` `0x0071DFA0`, `SetTextureMaps` `0x007234A0`, `SetTextureAnimation` `0x0071DEB0`, `CommitAndDrawIndexed` `0x0071ECB0`, `ShaderLib::Init` `0x00756AA0`, `Close` `0x0073E6A0`, `Reinit` `0x0073E740`, `RecomputeTechniquesByDetail` `0x0073E7E0` |
| [effect.hpp](../src/hyperlinked/patches/renderer/effect.hpp) | объявление `effect_patches::init()` | нет |
| [flare_renderer.cpp](../src/hyperlinked/patches/renderer/flare_renderer.cpp) | 9 detour'ов пула и отрисовки flare | `eRenderLightFlare` `0x0074D330`, `eRenderLightFlarePool` `0x007507D0`, `eInitLightFlarePool` `0x0073A170`, `eResetLightFlarePool` `0x0073A1F0`, `FlarePool::FlarePool` `0x00749C10`, `~FlarePool` `0x00749C80`, `Lock` `0x00749CB0`, `Unlock` `0x00749E50`, `Render` `0x00749E80` |
| [flare_renderer.hpp](../src/hyperlinked/patches/renderer/flare_renderer.hpp) | объявление `flare_renderer_patches::init()` | нет |
| [light_renderer.cpp](../src/hyperlinked/patches/renderer/light_renderer.cpp) | типизированные `__cdecl` адаптеры освещения | 7 функций: `elSetupLights` `0x00746A00`, `elSetupEnvMap` `0x007397B0`, `elResetLightContext` `0x00739920`, `elSetupLightContext` `0x007472D0`, `elCloneLightContext` `0x00747340`, `elRotateLightContext` `0x00746520`, `elQueryLightDatabase` `0x00746230` |
| [light_renderer.hpp](../src/hyperlinked/patches/renderer/light_renderer.hpp) | объявление `light_renderer_patches::init()` | нет |
| [renderer.cpp](../src/hyperlinked/patches/renderer/renderer.cpp) | detour кадра рендера | `RenderPlat::Frame::Render` `0x007311B0` |
| [renderer.hpp](../src/hyperlinked/patches/renderer/renderer.hpp) | объявление `renderer_patches::init()` | нет |
| [targets.cpp](../src/hyperlinked/patches/renderer/targets.cpp) | detour обновления render view | `eRenderView::Update` `0x007498F0` |
| [targets.hpp](../src/hyperlinked/patches/renderer/targets.hpp) | объявление `target_patches::init()` | нет |
| [view.cpp](../src/hyperlinked/patches/renderer/view.cpp) | detour'ы матриц вида, light context и рендера | `eViewPlatInfo::CalculateViewMatricies` `0x0071B780`, `eView::SetupWorldLightContext` `0x00559DE0`, `eViewPlatInterface::Render` `0x00729320` |
| [view.hpp](../src/hyperlinked/patches/renderer/view.hpp) | объявление `view_patches::init()` | нет |
| [world_renderer.cpp](../src/hyperlinked/patches/renderer/world_renderer.cpp) | detour'ы конвейера мира | `RenderWorldInGame` `0x00727230`, `CreateRenderingModel` `0x00727930`, `CreateRenderingStrip` `0x00727780`, `SortModelsAndDrawWorld` `0x0072C9B0`, `DepthShaderPrepass` `0x007275A0` |
| [world_renderer.hpp](../src/hyperlinked/patches/renderer/world_renderer.hpp) | объявление `world_renderer_patches::init()` | нет |
| [sections.cpp](../src/hyperlinked/patches/streamer/sections.cpp) | 13 detour'ов `VisibleSectionManager`/`boundary`; 73 `hook::set` под `USE_HYPER_VISIBILITY` | в том числе `VisibleSectionBoundary::GetDistanceOutside` `0x0079B970`, `GetDrivableSection` `0x007A3290`, `GetDepthName` `0x007A00F0`, `GetSectionsToLoad` `0x007A2FC0`, `FindBoundary` `0x007A0370`, `FindDrivableSection` `0x007A0590`, `FindClosestBoundary` `0x007A03E0`, `AllocateUserInfo` `0x007A0270`, `UnallocateUserInfo` `0x007A02C0`, `EnableGroup` `0x0079BFB0`, `DisableGroup` `0x0079BFE0`, `Loader` `0x007A8880`, `Unloader` `0x007A0310` |
| [sections.hpp](../src/hyperlinked/patches/streamer/sections.hpp) | объявление `section_patches::init()` | нет |
| [streamer.cpp](../src/hyperlinked/patches/streamer/streamer.cpp) | 53 detour'а `TrackStreamer`; 161 `hook::set` под `USE_HYPER_STREAMER` | в том числе `ActivateSection` `0x0079E670`, `AddCurrentStreamingSections` `0x0079E8F0`, `AllocateSectionMemory` `0x0079EA00`, `DetermineCurrentZones` `0x007A4850`, `DetermineStreamingSections` `0x007A4680`, `HandleLoading` `0x007A7230`, `Loader` `0x0079E440`, `Unloader` `0x007A2680`, `SwitchZones` `0x007A7F10` |
| [streamer.hpp](../src/hyperlinked/patches/streamer/streamer.hpp) | объявление `streamer_patches::init()` | нет |
| [collision.cpp](../src/hyperlinked/patches/world/collision.cpp) | detour'ы конструктора/деструктора collision assets | `WCollisionAssets::WCollisionAssets` `0x0080E460`, `~WCollisionAssets` `0x0080E5D0` |
| [collision.hpp](../src/hyperlinked/patches/world/collision.hpp) | объявление `collision_patches::init()` | нет |
| [world.cpp](../src/hyperlinked/patches/world/world.cpp) | detour'ы инициализации topology/scenery групп | `SetupTopologyAndScenery` `0x007990A0`, `InitTopologyAndSceneryGroups` `0x006A8A80`, `RedoTopologyAndSceneryGroups` `0x006A8AD0` |
| [world.hpp](../src/hyperlinked/patches/world/world.hpp) | объявление `world_patches::init()` | нет |
| [generic.cpp](../src/hyperlinked/patches/generic.cpp) | прямые правки общих мест загрузки/выгрузки | `hook::nop`: `LoadChunks` `0x006AD922` (5), `UnloadChunks` `0x006A8449` (10), `bFreeTextureAssets` `0x007260AB` (2), `bFreeMeshAssets` `0x00725B55` (2), `TrackStreamer::DetermineCurrentZones` `0x007A486D` (1); `hook::set`: `0x007A895D` = `0xB6` (`VisibleSectionManager::Loader`), `0x0055A018` = `0x100` (`eInitTextures`), `0x007A486B` = `0xC033` (`TrackStreamer::DetermineCurrentZones`) |
| [generic.hpp](../src/hyperlinked/patches/generic.hpp) | объявление `generic_patches::init()` | нет |
| [main.cpp](../src/hyperconsole/main.cpp) | автономная консольная утилита: парсер minidump (`udmpparser`) и печать пулов памяти | не патчит игру; читает dump-файл по пути, заданному в коде |

Всего в каталогах 47 файлов: 24 `.cpp`, 22 `.hpp`, 1 `.h`. Из них 186 вызовов `hook::jump` в `.cpp`; `targets.cpp` при этом не вызывается из `patches::init()` (см. ниже).

## Контракты и инварианты

### ABI и соглашения вызова

- Перехваты рассчитаны на x86: используются `esp`, `ecx`, инлайн-ассемблер MSVC (`__asm`) и `__declspec(naked)`. Проект содержит конфигурации x86 и x64, но данные конструкции описывают только x86.
- Naked-detour сам управляет стеком. Он сохраняет `eax`/`ebx`/`ecx`/`edx`/`esi`/`edi` (в разных файлах набор немного отличается), повторно кладёт аргументы, вызывает реконструкцию и либо делает `retn` с очисткой повторно положенных аргументов, либо `retn N` для `__thiscall`-функций с аргументами. Комментарии в коде явно фиксируют: `retn N` возвращается вызывающему, а не в оригинальную функцию.
- Для `__thiscall` указатель `this` передаётся в `ecx`. Там, где оригинальный аргумент нужно использовать как `this`, detour делает `mov ecx, [esp + ...]` (например, `detour_setup_world_culling` и slot-pool detour'ы).
- Часть detour'ов типизирована, а не naked: в `light_renderer.cpp` это `__cdecl`-адаптеры с сигнатурами `light::context::dynamic*`, `light::shaper_rigorous*`, `matrix4x4*` и т. п.; в `effect.cpp` есть обычная функция `set_current_pass_internal`; в `memory.cpp` — обычные `init_car_loader_pool` и `reset_frame_pool`.
- Для возврата `bool` из реконструкции некоторые detour'ы делают `and eax, 0x000000FF` с комментарием `hack !!!` (`streamer.cpp`, `sections.cpp`, `scenery.cpp`, `world_anim.cpp`, `memory.cpp`).
- В `detour_el_setup_lights` проверяется только `context == nullptr` (возврат `-1`), после чего `*shaper` разыменовывается без проверки `shaper`. В `detour_el_setup_light_context` проверяются и `context`, и `shaper` (возврат `0`). В `detour_el_setup_envmap` `context` и `inst_trs` разыменовываются без проверок. Это наблюдаемое поведение адаптеров, а не доказанная безопасность недопустимых указателей.
- В `detour_el_clone_light_context` параметр `base` принимается «для точности ABI», но, по комментарию, не используется ни оригиналом, ни реконструкцией.

### Инициализация и порядок

- Единственная точка входа — `DllMain`; до `patches::init()` проверяется только адрес точки входа. Это не проверка хэша, версии или целостности всего EXE.
- `patches::init()` вызывает группы в фиксированном порядке (см. выше). `memory_patches::init()` выполняется до рендера и стримера; `section_patches::init()` до `streamer_patches::init()`; `collision_patches` и `world_patches` последние.
- `loader_patches::init()` закомментирован в `patches.cpp`, поэтому два detour'а из `loader.cpp` не устанавливаются на этом пути.
- `target_patches::init()` нигде не вызывается из `patches::init()`: `targets.cpp` содержит detour для `eRenderView::Update`, но группа не зарегистрирована в агрегаторе.
- Прямые правки `hook::set`/`hook::nop` выполняются в момент инициализации и меняют память образа игры; они не являются отложенными.
- В `memory_patches::init()` после основных detour'ов выполняется `frame_pool::instance.init(0x100000)` (1 MB) и ставится jump на `0x007314CF`, возвращающийся на `0x007314D4`; в коде это помечено как `TEMPORARY`.

### Условная компиляция

Большие блоки замены указателей включаются только при `USE_HYPER_VISIBILITY` (`sections.cpp`) и `USE_HYPER_STREAMER` (`streamer.cpp`). В `premake5.lua` оба макроса перечислены в defines (строки 60–62 и 74–76), то есть в описанной конфигурации они должны быть определены; для другой конфигурации это unknown. Без макросов остаются только detour'ы, а прямые замены указателей не применяются.

## Нативные адреса и что реконструировано

Реконструкции находятся в `hyperlib` (`src/hyperlib`), а `src/hyperlinked` — это слой, который подменяет ими нативные функции. По областям:

- **Память и аллокаторы.** Подменяется `bMemory*`/`bMalloc`/`bFree` и масштабный набор `SlotPool`/`SlotPoolManager` в диапазоне `0x0046F400`–`0x00477BE0`; отдельно `CarLoader::SetMemoryPoolSize` `0x007E49A5` (после работы jumper возвращается на `0x007E49F0`) и `TrackStreamer::InitMemoryPool` `0x007A42E0`. `bMemoryCreatePersistentPool` после возврата записывает номер пула в `0x00A4E2AC`, `0x00A87C40` и `0x00A87C28` ([memory.cpp](../src/hyperlinked/patches/memory/memory.cpp)).
- **Стриминг и секции.** Подменяются десятки методов `TrackStreamer` (`0x00799ED0`–`0x007A8730`) и `VisibleSectionManager` (`0x0079B970`–`0x007A8880`). Дополнительно при включённых макросах переписываются глобальные указатели и поля (`streamer::instance`, `visible_section::manager::instance`, списки, счётчики, `memory_heap`, `enabled_groups` и др.) в десятках мест вызова ([streamer.cpp](../src/hyperlinked/patches/streamer/streamer.cpp), [sections.cpp](../src/hyperlinked/patches/streamer/sections.cpp)).
- **Рендер, камера, свет.** Подменяются кадр `RenderPlat::Frame::Render` `0x007311B0`, установка матрицы камеры `0x004822F0`, расчёт матриц вида `0x0071B780`, обновление render view `0x007498F0`, создание rendering model/strip `0x00727930`/`0x00727780`, сортировка и отрисовка мира `0x0072C9B0`, depth prepass `0x007275A0`, а также функции `eEffect`/`ShaderLib` и `el*Light*` ([camera.cpp](../src/hyperlinked/patches/renderer/camera.cpp), [view.cpp](../src/hyperlinked/patches/renderer/view.cpp), [world_renderer.cpp](../src/hyperlinked/patches/renderer/world_renderer.cpp), [effect.cpp](../src/hyperlinked/patches/renderer/effect.cpp), [light_renderer.cpp](../src/hyperlinked/patches/renderer/light_renderer.cpp)). Формат данных и известные ограничения описаны в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md); привязка параметров эффектов и шейдеров — в [SHADERS.md](SHADERS.md).
- **Scenery и мир.** Подменяются методы scenery-групп `0x0079F150`–`0x007A73F0`, инициализация topology/scenery `0x006A8A80`/`0x006A8AD0`/`0x007990A0`, конструкторы collision assets `0x0080E460`/`0x0080E5D0`, отсечение `0x007103C0`/`0x0079AFA0` ([scenery.cpp](../src/hyperlinked/patches/assets/scenery.cpp), [world.cpp](../src/hyperlinked/patches/world/world.cpp), [collision.cpp](../src/hyperlinked/patches/world/collision.cpp)).
- **Общие загрузчики.** Точечно правятся `LoadChunks` `0x006AD922`, `UnloadChunks` `0x006A8449`, освобождение текстур/мешей `0x007260AB`/`0x00725B55`, счётчик секций `0x007A895D`, пул текстур `0x0055A018` и `TrackStreamer::DetermineCurrentZones` `0x007A486B`/`0x007A486D` ([generic.cpp](../src/hyperlinked/patches/generic.cpp)).

## Владение, время жизни и потоки

- Объекты, на которые наводятся detour'ы, принадлежат игре: это её глобальные экземпляры (`streamer::instance`, `visible_section::manager::instance`, `slot_pool_manager::instance`, `frame_pool::instance`, `effect`/`shader_lib` и т. п.). Слой патчей не создаёт для них новый контейнер владения; `hook::set` заменяет ссылки в коде игры на адреса реконструированных глобальных объектов.
- Кадровый пул (`frame_pool::instance`) инициализируется в `memory_patches::init()` и сбрасывается через `reset_frame_pool()` (`instance.reset()` и `frame_pool::reset_buffers()`), подвешенный на `RenderPlat::Frame::Render`. Комментарий `TEMPORARY` указывает, что это временная схема, а не окончательная модель.
- Слоты и пулы освобождаются/расширяются соответствующими реконструкциями `SlotPool`/`SlotPoolManager`; конкретная модель владения слотом определяется реализацией в `hyperlib`, а не заголовками в `src/hyperlinked`.
- В `src/hyperlinked` и `src/hyperconsole` нет `mutex`, `atomic`, critical section или `Interlocked`-операций. Detour выполняется в контексте того потока, который вызвал нативную функцию. Потокобезопасность реконструкций исходниками не установлена: неизвестно, какие из перехваченных функций вызываются из нескольких потоков и какая синхронизация нужна.
- `hyperconsole` использует RAII: `FileMap_t` в деструкторе освобождает view, file mapping и handle; `UserDumpParser` хранит `MemBlock_t`, указывающие на отображённые данные, поэтому их время жизни ограничено временем жизни `FileMap_` внутри парсера ([main.cpp](../src/hyperconsole/main.cpp)).

## Нерешённое

- Точный `NFSC.exe`, его версия, базовый адрес и совпадение адресов для конкретной сборки: проверяется только точка входа `0x0087E926`. Адресная совместимость остальных 186 переходов не доказана.
- Поведение при наложении нескольких detour'ов на один адрес, порядок загрузки и chaining хуков: не установлено.
- Потокобезопасность и допустимые фазы вызова для каждого detour'а: не установлены; в коде нет синхронизации.
- Модель владения объектами игры и временем жизни указателей, которые заменяются через `hook::set`: не установлена полностью.
- `target_patches::init()` не зарегистрирован в `patches::init()`; `loader_patches::init()` закомментирован. Включены ли они в другой конфигурации, unknown.
- `framework.h` пуст; его предполагаемая роль unknown.
- В `hyperconsole/main.cpp` `main()` печатает таблицу параметров блоков и делает `return 0` до создания `UserDumpParser` и печати пулов; код после `return` недостижим в текущем виде. Путь к dump-файлу жёстко задан строкой в коде.
- В `memory.cpp` инициализация кадрового пула помечена `TEMPORARY`; окончательный механизм unknown.
- Комментарии в naked-detour'ах иногда называют не ту функцию, к которой относятся (например, `malloc` в `detour_setup_world_culling`); комментарии не являются доказательством контракта, контракт выводится из фактического ассемблера.
