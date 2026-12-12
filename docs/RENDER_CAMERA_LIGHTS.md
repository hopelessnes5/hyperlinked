# Данные рендера, камеры и освещения для in-process плагина

Это исследовательский черновик по исходникам Hyperlinked для Need for Speed: Carbon. Описано устройство внутренней памяти и реализация проекта, а не поддерживаемый публичный API. SHA-256 исследованного `NFSC.exe`: `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Это идентификатор исследованного файла, предоставленный для документа, а не доказательство совместимости всего проекта; точный номер версии здесь не установлен. Адреса ниже — абсолютные адреса, записанные в проекте для 32-битного процесса; применимость к конкретному EXE, его базовому адресу и установленным модификациям нужно проверить отдельно. Здесь нет подтверждения работы в игре, потокобезопасности, времени жизни объектов или актуальности данных на каждом представленном кадре.

`hyperlib` собирается как статическая библиотека, `hyperlinked` — как shared library; конфигурация проекта содержит x86 и x64, но приведённые ниже структуры и перехваты с регистрами `esp`/`ecx` описывают x86 ([premake5.lua](../premake5.lua), [camera.cpp](../src/hyperlinked/patches/renderer/camera.cpp)). Исходники не устанавливают публичный экспорт или стабильный ABI для доступа плагина. Например, `view::instance::views` и `platform_info::infos` — локальные C++-обёртки `array`, сконструированные на адресах памяти игры, а не доказанные экспорты DLL ([view.cpp:15](../src/hyperlib/renderer/view.cpp#L15)). Подключение этих заголовков и линковка библиотеки требуют отдельной проверки ABI, зависимостей и побочных эффектов инициализации; не подразумевается, что плагин может импортировать эти переменные из DLL.

## Виды и камера

Таблица содержит адрес начала данных, а не адрес указателя на массив. Размеры взяты из `ASSERT_SIZE` проекта; поля и выравнивание следует сверять с конкретной x86-сборкой.

| Адрес | Представление | Размер элемента | Назначение |
|---|---|---:|---|
| `0x00B4AF10` | `view::instance[view_id::count]` | `0x80` | Вид, флаг `active`, указатели `camera`, `pinfo`, `attached_target` |
| `0x00B1A780` | `view::platform_info[view_id::count]` | `0x1A0` | Матрицы и шесть плоскостей отсечения |
| `0x00B47A90` | `render_view[view_id::count]` | `0x1E0` | Копия параметров камеры и матриц для рендера |

Источники: [view.hpp:31](../src/hyperlib/renderer/view.hpp#L31), [view.hpp:76](../src/hyperlib/renderer/view.hpp#L76), [view.cpp:15](../src/hyperlib/renderer/view.cpp#L15), [targets.hpp:603](../src/hyperlib/renderer/targets.hpp#L603). Адрес элемента вычисляется как начало + числовой `view_id` × размер элемента. Индекс `player1` равен 1; `flailer` равен 0, далее идут `player2`, `player1_rvm`, виды отражений, glow, PIP, headlights, shadow и грани envmap. Полный порядок — [enums.hpp:53](../src/hyperlib/renderer/enums.hpp#L53). Нельзя считать каждый вид или проход основной камерой.

Практический путь чтения: после проверки EXE и фазы исполнения выбрать индекс вида, проверить `active`, затем прочесть его `camera` и `pinfo` как указатели, проверив их на null. Скопировать интересующие значения в собственный snapshot на изученной точке исполнения. Для матриц рендера можно изучать и соответствующий `render_view`, проверяя `has_camera`; он заполняется из `view`. Эти проверки не доказывают потоковую согласованность. При отсутствии камеры `render_view::update` сбрасывает `has_camera`, но не очищает скопированные поля камеры; `has_camera_mover` и поля `pinfo` обрабатываются независимо. При отсутствии `pinfo` матрицы вообще не перезаписываются. Поэтому прежнее содержимое не свидетельствует об актуальных данных ([targets.cpp:664](../src/hyperlib/renderer/targets.cpp#L664)).

`render_view::outside_view_type` по смещению `0xB8` записывается одним байтом из результата `camera_mover::outside_pov`; три следующих байта остаются без изменений. Нативные вызовы проверяют младший байт результата, но его полный смысл и допустимые значения не установлены. При отсутствии camera mover значение поля не обновляется; ориентироваться на него без `has_camera_mover` нельзя ([camera.hpp](../src/hyperlib/renderer/camera.hpp), [targets.cpp](../src/hyperlib/renderer/targets.cpp)).

Флаг `render_view::has_camera_mover` в `0xB0` — однобайтовый: нативный `render_view::update` по адресу `0x007498F0` записывает только `[this + 0xB0]` в обеих ветвях (`0x007499DE`, `0x007499FB`). Байты `0xB1..0xB3` не затрагиваются; `camera_mover_type` начинается с `0xB4`. Проект отражает это как `uint8_t` и явные три неизвестных байта, сохраняя смещения следующих полей и размер `render_view` (`0x1E0`). В текущем исходнике флаг только записывается в `render_view::update`; других чтений `has_camera_mover` не найдено. Доказательство относится к сохранённому Ghidra-анализу `rea-temp/render-view-rea710.json`; поведение другой версии EXE и исполнение в игре отдельно не подтверждены.

`camera::params` занимает `0xF0`, `camera` — `0x2F0`; последняя содержит `current_key`, `previous_key`, `velocity_key`. В параметрах есть матрица, position, direction, FOV типа `uint16_t`, near/far и настройки DOF ([camera.hpp:17](../src/hyperlib/renderer/camera.hpp#L17), [camera.hpp:150](../src/hyperlib/renderer/camera.hpp#L150)). `set_camera_matrix` копирует current в previous только если обновление не остановлено; позиция и направление вычисляются из матрицы, а внешний режим Trolli может подменять вход ([camera.cpp](../src/hyperlib/renderer/camera.cpp)). Не следует интерпретировать строку переноса матрицы напрямую как мировую позицию камеры.

При выборе матрицы setter, если `use_matrix` ненулевой, читает 32-битное управляющее значение по `0x00A9E6BC`; затем условно обновляет отдельное значение по `0x00A8ABB4` до копирования матрицы. Это наблюдение по инструкциям оригинала, а не установленный контракт синхронизации или назначение второго значения за пределами setter ([trolli.hpp](../src/hyperlib/online/trolli.hpp), [camera.cpp](../src/hyperlib/renderer/camera.cpp)).

`previous_key` отражает предыдущее состояние на вызове setter с разрешённым обновлением, а не обязательно предыдущий представленный кадр; ветвь `clear_velocity` может дополнительно приравнять его к новому current ([camera.cpp](../src/hyperlib/renderer/camera.cpp)). Угол FOV представлен как 16-битная доля полного оборота, перед тангенсом код берёт целочисленную половину. При нулевых аргументах near/far функция расчёта матриц подставляет значения камеры ([math.hpp:1111](../src/hyperlib/math.hpp#L1111), [view.cpp:176](../src/hyperlib/renderer/view.cpp#L176), [view.cpp:210](../src/hyperlib/renderer/view.cpp#L210)). `current_key` и `pinfo` обновляются отдельно и могут относиться к разным моментам даже при неподвижных списках; в частности, вызов setter сам по себе не подтверждает, что `pinfo` уже пересчитан.

В сохранённом псевдокоде оригинального setter `0x004822F0` вычисление скорости position, direction и target записывает только xyz; компоненты w сохраняют прежнее содержимое. Реализация setter следует этому поведению. C++-конструктор проекта инициализирует три блока параметров нулями до установки явных значений и первого setter: это устраняет чтение неинициализированных полей этих блоков при первом вызове, но соответствие нативному конструктору не установлено. `flare_renderer` вычисляет четырёхмерную длину скорости позиции, поэтому её w влияет на результат; начальное значение в игре и поведение в игре отдельно не подтверждены ([camera.cpp](../src/hyperlib/renderer/camera.cpp), [flare_renderer.cpp](../src/hyperlib/renderer/flare_renderer.cpp)). `vector4::negate`, применяемая к позиции, также меняет только xyz.

Скорость FOV вычисляется из разности текущего и предыдущего 16-битных углов по модулю 65536 до деления на время; это не знаковая кратчайшая разность углов. Результат усечения хранится в 16 битах. Для значений вне диапазона знакового 64-битного результата реконструкция записывает ноль; точное соответствие пограничного округления x87 оригиналу не установлено ([camera.cpp](../src/hyperlib/renderer/camera.cpp)).

`platform_info` хранит view, projection, их произведение, две матрицы с именем non-jittered и clipping planes. В реализации `view_projection = view * projection`; преобразование точки использует строковый вектор с переносом в `m41..m43` ([math.cpp:502](../src/hyperlib/math.cpp#L502), [view.cpp:213](../src/hyperlib/renderer/view.cpp#L213)). Проекция учитывает FOV, размеры render target и особые коэффициенты player/reflection; её `m22` отрицательна ([view.cpp:186](../src/hyperlib/renderer/view.cpp#L186), [math.cpp:877](../src/hyperlib/math.cpp#L877)). Non-jittered projection строится со смещением near и far на `0.005`, а её произведение пересчитывается только при `calculate_frustum=true`. При отсутствии камеры в этой функции только view и projection становятся identity: остальные поля могут остаться прежними ([view.cpp:268](../src/hyperlib/renderer/view.cpp#L268)). Соглашения и преобразование координат целевого плагина необходимо проверить отдельно.

## Порядок кадра и возможные точки наблюдения

В реализации Hyperlinked `renderer::render` обновляет headlight views, затем матрицы активных `view::instance` **или** видов envmap, затем все `render_view`. После подготовки сцена выполняется, если reset не нужен или выполнен успешно; внутри этой ветви world lights и мир обрабатываются при отсутствии проигрываемого фильма. Проверка запроса reset сравнивает результат `TestCooperativeLevel` с `D3DERR_DEVICENOTRESET`, а результат `BeginScene` здесь не проверяется. World light context обновляется только для активных player1, player2 и player1_rvm. Далее идут frontend, `EndScene`, ожидание/`Present`, сброс frame pool и счётчик кадра ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp)). Рендер мира включает отдельные отражения, envmap, RVM, player1/player2 и PIP ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp)). Это порядок конкретной реализации, а не гарантия одной операции на отображённый кадр или готовой внешней точки синхронизации. Инициализация, reset устройства, стриминг и другие режимы требуют отдельного изучения.

Практические окна наблюдения описывают только порядок кода, а не проверенные безопасные точки чтения.

- До проверки cooperative reset и movie gate (после возможного reinit_renderer reset): renderer::update_render_views вызывает render_view::update для всех view IDs, затем shader_lib::set_headlights проходит по effects. Headlight-массивы записываются только эффектам, у которых есть все три handles; значения берутся из player1/player2 headlight views без проверки has_camera и без гарантии последующего draw. Вызов render_view::update для всех IDs также сам по себе не доказывает актуальность каждой камеры ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [effect.cpp:1071](../src/hyperlib/renderer/effect.cpp#L1071), [effect.cpp:1081](../src/hyperlib/renderer/effect.cpp#L1081)).
- Если reset gate пропускает рендер и movie не играет, update_world_lights рассматривает только player1, player2 и player1_rvm, пропуская неактивные views. setup_world_light_context обнуляет прежний указатель и сохраняет новый контекст только после успешного выделения из frame pool; при неудаче он остаётся null. Контексты относятся к frame pool и не должны удерживаться после reset_buffers/reset. Эти границы описывают время хранения в коде, но не подтверждают безопасную фазу для чтения, потокобезопасность или согласованность со streaming ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [view.cpp:410](../src/hyperlib/renderer/view.cpp#L410), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp)).
- В последующем render_world выполняются time_of_day и проходы world, RVM, player и PIP. Отражения запускаются при включённом road_reflection_detail, а envmap — при ненулевом vehicle_reflection_rate во время гонки; при culling могут создаваться scenery contexts для lit-моделей с матрицей объекта, если squared distance не превышает 150² в координатных единицах сравнения и allocation успешен. Если такая близкая allocation не удалась, общий fallback не устанавливается; для дальнего lit-объекта передаётся уже имеющийся view.world_light_context, который может быть null или не обновлён для этой view. elQueryLightDatabase остаётся фильтрованным запросом для позиции и ограниченным по ёмкости; статические pack не имеют enabled-флага; источники state::on из загруженных static packs и включённых dynamic packs — лишь выбранная политика перечисления, не точный результат query и не полный inventory сцены ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [culling.cpp:305](../src/hyperlib/renderer/culling.cpp#L305), [culling.cpp:313](../src/hyperlib/renderer/culling.cpp#L313), [culling.cpp:324](../src/hyperlib/renderer/culling.cpp#L324), [lights.hpp:65](../src/hyperlib/assets/lights.hpp#L65), [lights.hpp:115](../src/hyperlib/assets/lights.hpp#L115), [light_renderer.cpp:301](../src/hyperlib/renderer/light_renderer.cpp#L301), [light_renderer.cpp:384](../src/hyperlib/renderer/light_renderer.cpp#L384)).


Обновление видов выполняется до проверки cooperative reset через `wants_renderer_reset` и до ветви проигрывания фильма, поэтому само по себе не доказывает последующий рендер мира. Отдельная ветвь `reinit_renderer` может вызвать reset ранее обновления видов ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp)). В ветви рендера мира `update_world_lights` предшествует `render_world`, внутри которого вызываются `update_time` и `update_sun_moon` ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp)). Снимок на произвольной фазе потенциально объединяет значения, обновлённые на разных этапах; согласованность и связь с представленным кадром не подтверждены.

`update_sun_moon` читает `sun_direction` и вычисляет яркость луны, а `renderer::render_world` до per-view проходов вызывает `time_of_day::update_time()`, которая отдельно обновляет время и направление/позицию солнца ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [time_of_day.cpp:144](../src/hyperlib/renderer/time_of_day.cpp#L144)). `time_of_day::update(float)` реконструирована в проекте: main, reflection и envmap рендереры передают ей `cloud_intensity` соответствующего вида ([main_view_renderer.cpp:48](../src/hyperlib/renderer/per_view/main_view_renderer.cpp#L48), [reflection_renderer.cpp:34](../src/hyperlib/renderer/per_view/reflection_renderer.cpp#L34), [env_map_renderer.cpp:34](../src/hyperlib/renderer/per_view/env_map_renderer.cpp#L34)); функция ограничивает `sun_direction.z` для расчёта `cloud_desired`, а `cloud_intensity` берёт из аргумента или из override, если он включён.

[Выборка профилей](../src/hyperlib/renderer/time_of_day.cpp#L45) зависит от `cloud_intensity`. При включённом visual treatment [смешивание](../src/hyperlib/renderer/time_of_day.cpp#L83) с коэффициентом `cloud_desired` ведёт от дневной пары к сумеречной. При выключенном используются четыре профиля с числовыми ключами.

После [update](../src/hyperlib/renderer/time_of_day.cpp#L216) плагину нужно скопировать данные нужного вида до следующего вызова. Оба этапа обрабатывают 25 чисел — RGB у `current.diffuse_color`, `ambient_color`, `specular_color`, `fog_sky_color`, `fog_haze_color` и отдельного `some_color`, а также семь скаляров `current` (два коэффициента автомобиля и окружения и пять параметров тумана). После смешивания отдельно устанавливается `current.ambient_color.a = 4.0f`. Остальные alpha и `car_shadow_color` эта операция не обновляет. Назначение `some_color` и безопасная фаза чтения в игре не подтверждены.

`frame_counter` увеличивается после попытки Present и сброса pool: это не атомарный счётчик, не fence и не доказательство успешно представленного кадра ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [renderer.cpp](../src/hyperlib/renderer/renderer.cpp)).

Входы по следующим адресам уже заменяются проектными `hook::jump`: frame render `0x007311B0`, calculate matrices `0x0071B780`, camera matrix `0x004822F0`, render-view update `0x007498F0`, создание rendering model `0x00727930`, сортировка и отрисовка мира `0x0072C9B0`, light query `0x00746230`, setup lights `0x00746A00`, setup light context `0x007472D0` ([renderer patch](../src/hyperlinked/patches/renderer/renderer.cpp#L38), [view patch](../src/hyperlinked/patches/renderer/view.cpp#L129), [camera patch](../src/hyperlinked/patches/renderer/camera.cpp#L43), [targets patch](../src/hyperlinked/patches/renderer/targets.cpp#L41), [world patch](../src/hyperlinked/patches/renderer/world_renderer.cpp#L193), [light patch](../src/hyperlinked/patches/renderer/light_renderer.cpp#L53)). Второй detour на тех же входах может перезаписать первый; порядок загрузки, chaining и соглашение вызова нужно проверять для конкретной конфигурации. Это не готовые callbacks и не подтверждённые безопасные точки интеграции.

## Геометрия и материалы

Исходная цепочка данных: `geometry::model` → указатель `solid` → `solid::pinfo` → `mesh_entry_table` и `submesh_count`. `solid` также содержит таблицы текстур и light materials; `mesh_entry` содержит индексы текстур, `light_material_table_index`, `material_key`, тип шейдера, counts, файловый и D3D9 буферы вершин; файловый и D3D9 индексные буферы находятся в `geometry::platform_info`. Типы и размеры находятся в [geometry.hpp:164](../src/hyperlib/assets/geometry.hpp#L164), [geometry.hpp:204](../src/hyperlib/assets/geometry.hpp#L204), [geometry.hpp:230](../src/hyperlib/assets/geometry.hpp#L230), [geometry.hpp:316](../src/hyperlib/assets/geometry.hpp#L316), [geometry.hpp:396](../src/hyperlib/assets/geometry.hpp#L396). Значение `light_material_table_index == 0xFF` выбирает default material, а не элемент таблицы; прочие индексы и таблицу следует проверять по фактическому счётчику ([view.cpp:446](../src/hyperlib/renderer/view.cpp#L446)). Формат вершин, владение и доступность CPU-данных отдельно не установлены.

Для конкретной отправки рендеру `rendering_model` содержит указатели на mesh или strip, solid, effect, световой контекст, light material, `local_to_world`, blend matrices, texture info и D3D9 textures ([world_renderer.hpp:32](../src/hyperlib/renderer/world_renderer.hpp#L32)). При создании записи эти указатели присваиваются, а не копируют соответствующие объекты ([world_renderer.cpp:189](../src/hyperlib/renderer/world_renderer.cpp#L189)). `light_material::data` содержит diffuse/specular/envmap параметры, но их имена сами по себе не доказывают совместимость с PBR ([geometry.hpp:13](../src/hyperlib/assets/geometry.hpp#L13)).

Очередь rendering models расположена по `0x00AB2780`, её ёмкость `0x1000`, размер элемента `0x68`; `0x00AB0BF0` содержит счётчик, а `0x00B1DB90` — адрес переменной-указателя на порядок отрисовки ([world_renderer.hpp:103](../src/hyperlib/renderer/world_renderer.hpp#L103)). Создание записей model и strip выполняется только пока счётчик меньше ёмкости; при заполненной очереди новые записи этими функциями не добавляются ([world_renderer.cpp:193](../src/hyperlib/renderer/world_renderer.cpp#L193), [world_renderer.cpp:237](../src/hyperlib/renderer/world_renderer.cpp#L237)). Очередь сортируется и сбрасывается во время рендера, в том числе в depth prepass ([world_renderer.cpp:325](../src/hyperlib/renderer/world_renderer.cpp#L325), [world_renderer.cpp:418](../src/hyperlib/renderer/world_renderer.cpp#L418)). Поэтому это временная очередь прохода, а не полный или устойчивый список объектов сцены; сырые указатели нельзя считать действительными после прохода или стриминга.

## Источники света

`light::instance` (`0x60`) содержит key, type, attenuation, shape, state, color, position, radius, direction, intensity, far_start/end, falloff и section ([lights.hpp:11](../src/hyperlib/assets/lights.hpp#L11), [lights.hpp:45](../src/hyperlib/assets/lights.hpp#L45)). `type` последовательно: ambient=0, directional=1, omni=2, spot=3, exclude=4, spot_headlight=5; `state`: off=0, on=1. Значения attenuation и shape описаны там же. Единицы величин и физическая интерпретация intensity не установлены.

Статический intrusive-список пакетов находится непосредственно по `0x00B479D4`; в `light::pack` есть указатель `lights` и значение `light_count`, а также дерево и номер секции ([lights.hpp:65](../src/hyperlib/assets/lights.hpp#L65)). Первый bundle `rea-temp/sentinel-xrefs-2026-12-10T19-25-11.656Z.json` сообщил xrefs `0x7460FF` и `0x746106` к `0x00B479D8`, не декодировав направление доступа. Поздний `rea-temp/sentinel-callflow-evidence-2026-12-10T19-45-36.031Z.json` содержит декодирование: `0x7460FF` читает ИЗ `[0x00B479D8]` в `EAX`, а `0x746106` записывает `ESI` ПО адресу `[0x00B479D8]` (`ev_27cc5ec4e4964932eb7a049c3378e3c81da6a4d621e1b08a935d41a74dbd836e`, `ev_090af4f3b838bcb8b555f304cd48c065250bae86f80dca3bde59c0df43ef29f4`). Границы содержащей функции и семантика значения не установлены.

В `0x007E55E0` игра сначала замыкает обе ссылки пустого списка на его головной узел по `this + 0x140C`. Затем в `0x007E5FEE` она вызывает `0x007BEE10` с тем же объектом. Эта функция заполняет пакет `Car Lights` по `this + 0x13E0`. Имя начинается по `this + 0x13E8`. Цикл использует счётчик из `0x00A732A0` и связывает записи по `this + 0x1414 + i * 0x68` во вложенный список. Имена строятся по шаблону `%s:%s` из имени объекта и `HEADLIGHT` или `TAILLIGHT`.

В конце `0x007461E0(this + 0x13E0)` добавляет пакет в глобальный список с головным узлом `0x00B4CF20`. При обходе из плагина различайте узел пакета и головной узел его записей по смещению `+0x2C` от пакета. Наблюдаемый счётчик цикла не доказывает вместимость массива. [Источники и ограничения анализа](../.agents/skills/hyperlinked-reconstruction/references/evidence.md).

**Когда читать координаты.** При регистрации все записи получают позицию `(0, 0, 0)`, направление `(0, 0, 1)` и интенсивность `1.0`. Даже при включённых пакете и записи это начальные значения. По факту вставки нельзя определить положение фары в мире. Для привязки к виду нужно установить момент дальнейшего обновления. Нулевые координаты сами по себе не служат признаком недействительной записи.

Нативная функция `0x007CCAD0` вызывает обновление `0x007BF810` на `0x007CCADF`. Проект обращается к `0x007CCAD0` через `vehicle_render_conn::render_flares`. Обновление перебирает массив объектов по `0x00B77DB4` с количеством по `0x00B77DBC` и обрабатывает только объекты с нулевым байтом `+0x60`, значением `3` в dword `+0x24` и ненулевым указателем `+0x40`. Имена и смысл этих условий пока не установлены.

При инициализации [flare_renderer_patches](../src/hyperlinked/patches/renderer/flare_renderer.cpp) заменяет этот вызов на [vehicle_render_conn::update_world_car_lights](../src/hyperlib/renderer/vehicle_render_conn.cpp), если исходные пять байтов совпадают с исследованными. Если байты отличаются, вызов остаётся прежним. Новая реализация при количестве профилей больше двух передаёт управление оригиналу до записи. Она пропускает объекты с нулевым указателем матрицы и считывает количество профилей и список объектов один раз за вызов. Нативный код не проверяет указатель матрицы и перечитывает части этих данных в цикле. При изменении списка во время обхода поведение может различаться. Вычисления в новом игровом пути могут округляться иначе, чем оригинальные операции x87. Проверка одной инструкции не подтверждает совместимость всей версии EXE; игровые адреса и доступ к ним должны соответствовать исследованной версии.

Для каждой из `[0x00A732A0]` записей по `[объект+0x40] + 0x1414 + i*0x68` функция записывает direction как первые три float матрицы по указателю `[объект+0x30]`, умноженные на float по `0x009C2478` для индекса 0 или `0x009EEC7C` для остальных. Position равна компонентам матрицы `+0x30/+0x34/+0x38` плюс полученное направление, умноженное на float по адресу `0x00A73284+i*4`. Одновременно обновляются цвет, радиус, параметры затухания, а номер секции устанавливается в ноль. Интенсивность, состояние источника и флаг пакета эта функция не меняет. В оригинале матрица читается без проверки указателя в этом участке. В текущем пути проекта `update_world_lights` вызывается раньше `submit_car_flares`, поэтому свежесть данных при обновлении контекстов этим вызовом не подтверждается. Наблюдения основаны на статическом анализе одного EXE и не определяют безопасную фазу чтения для плагина.

[light::update_car_light](../src/hyperlib/assets/lights.cpp) реализует эту часть для одной записи, подготовленной проектным API. Вызывающий код передаёт актуальную матрицу, цвет первой фары и индекс профиля, а также отвечает за обход и исключительный доступ. Функция ограничивает индекс двумя профилями и не подключена к игровому пути. [light::update_car_lights](../src/hyperlib/assets/lights.cpp) пакетно проходит фактический `pack.lights` в порядке вставки: проверка связей живых узлов и предела в два узла выполняется до любых записей. Корректный пустой список завершается успешно. Проверка не подтверждает действительность указателей и длину массива матриц. Для соответствия индексов матрицам требуется живой пакет, подготовленный `prepare_car_lights`, стабильное хранилище, исключительный доступ и отсутствие посторонних узлов; transforms подаются в том же порядке. Ни одна из функций не меняет state или enabled-флаг. Побитовое совпадение вычислений с x87 и поведение в игре не проверялись.

Смещения ниже отсчитываются от начала [light::dynamic](../src/hyperlib/assets/lights.hpp#L115), включая две ссылки списка. Указатель на базовый `light::instance` уже сдвинут на восемь байт. Не применяйте это смещение повторно.

| Смещение | Поля | Что задаёт `0x007BEE10` |
| --- | --- | --- |
| `+0x0C…0x0F` | type, attenuation, shape, state | Для индекса 0 тип `spot_headlight`, для остальных `spot`. У всех `far`, `circle`, `on` |
| `+0x10`, `+0x14` | exclude_key, color | Ключ исключения 0. Первый цвет берётся из объекта по `+0x14E4`, остальные из таблицы |
| `+0x18`, `+0x24` | position, radius | Начало координат и радиус из таблицы |
| `+0x28`, `+0x34` | direction, intensity | Ось +Z и единичная интенсивность |
| `+0x38`, `+0x3C`, `+0x40` | far_start, far_end, falloff | Табличные параметры. Значение far_end преобразуется из беззнакового 16-битного числа во float |
| `+0x46…0x67` | name | До 33 байт имени и завершающий ноль |

Нативная `0x007BEE10` не записывает `key` по `+0x08` и `section_number` по `+0x44`. До неё вызывается конструктор записей, его поведение пока не восстановлено. Проектная `prepare_car_lights` явно устанавливает оба поля в ноль перед публикацией записей. Это выбранное поведение для проектного API, соответствие нативному конструктору не установлено. Инициализация не гарантирует уникальности ключа или имени. Не сохраняйте адрес узла как постоянный идентификатор между кадрами.

**Отсоединение и срок жизни.** `0x7461E0` проверяет только нулевой указатель и вставляет пакет в хвост. При замене объекта в `0x7E6F20` игра берёт прежний указатель из поля `+0xBF8`, вызывает `0x7D5280`, освобождает объект и обнуляет поле. При необходимости она выделяет `0x3260` байт и вызывает `0x7E55E0` для нового объекта. Даже совпадение адреса после замены не гарантирует, что источник прежний.

В `0x7D5280` сначала вызывается `0x746210` для пакета по смещению `+0x13E0`. Затем игра отсоединяет встроенные записи по счётчику с шагом `0x68`, передаёт массив из двух элементов процедуре разрушения и отдельно отсоединяет и освобождает оставшиеся узлы вложенного списка. Тело обратного вызова `0x74B8A0` не восстановлено. Удаление сшивает соседей и оставляет старые ссылки в узле. Ненулевые ссылки не подтверждают членство в списке. Для плагина сохраняйте значения в пределах согласованной фазы обхода. Безопасная точка синхронизации с удалением пока не установлена.

**Граница реализации C++.** [light::prepare_car_lights](../src/hyperlib/assets/lights.cpp) воспроизводит подготовку и регистрацию. В игровой путь функция пока не подключена. Она меняет глобальный список, поэтому для чтения из плагина её вызывать не следует. Форматирование ограничено размером поля имени. Побайтовое совпадение хвоста строки с игровыми функциями копирования не установлено.

Вызывающий код предоставляет новый пакет, массив новых записей, его ёмкость, имя машины и цвет первого источника. Память должна оставаться по тем же адресам до отсоединения узлов. В C++ добавлены проверки свободных ссылок, пустоты списка, входных указателей и ёмкости до изменения пакета. Даже при большом массиве принимается максимум два профиля — между началом таблицы имён `0x00A73298` и счётчиком `0x00A732A0` помещаются два 32-битных указателя. При нулевом счётчике регистрируется пустой пакет. После `linked_list::remove` старые ссылки в узле сохраняются, поэтому одного удаления недостаточно для повторной подготовки.

Для пакета после успешного `prepare_car_lights` вызывайте `light::detach_car_lights` до освобождения памяти, при исключительном доступе и без сторонних узлов. Она снимает пакет и его записи, обнуляет связи для повторного использования и оставляет память вызывающему коду. В отличие от игрового пути используется фактический список, без повторного чтения глобального счётчика. Функция не предназначена для пакетов, принадлежащих игре.

`elQueryLightDatabase` читает все четыре байта `enabled` по смещению `+0x28` пакета. При ненулевом значении вложенный список обходится до его головного узла или нулевой ссылки. Реализация обходит статическое AABB-дерево и включённые динамические пакеты, фильтрует источники и формирует выборку под объект; статическая выборка ограничена десятью, ambient обрабатывается отдельно, в массив попадают omni, spot и spot_headlight. Общая ёмкость массива — `0x18`, читать следует только число элементов, возвращённое query ([light_renderer.cpp:301](../src/hyperlib/renderer/light_renderer.cpp#L301), [light_renderer.cpp:384](../src/hyperlib/renderer/light_renderer.cpp#L384), [light_renderer.hpp](../src/hyperlib/renderer/light_renderer.hpp)). Результат query не является полным inventory сцены и может повторяться для разных объектов. `light::context::dynamic` — подготовленный набор матриц и harmonics, а не список исходных источников ([lights.hpp:139](../src/hyperlib/assets/lights.hpp#L139)).

### Проекторы фар в шейдерах

Для воспроизведения освещения дорожного покрытия полезны два слота `player1_headlight` и `player2_headlight` (номера 9 и 10). Они описывают проекторы. Имена слотов не устанавливают личность водителя, левую или правую фару и соответствие узлам `Car Lights`. Блики и маркеры кузова хранятся отдельно.

В исследованном EXE нативный выбор `0x0074A4E0` перебирает кандидатов. Он рассматривает записи с полем `+0x24 >= 2`, нулевым байтом `+0x60`, ненулевым указателем `+0x40` и двумя младшими битами поля владельца `+0x30C0`, установленными одновременно. В первую очередь используются кандидаты, для которых поле по цепочке `[кандидат+0x3C]+0x478` равно нулю. Кандидаты со значением 2 сохраняются для заполнения оставшихся слотов. При нулевом указателе `+0x3C` функция возвращает значение 8. Имена полей и смысл категорий пока не установлены.

[renderer::update_headlight_views](../src/hyperlib/renderer/renderer.cpp) восстанавливает этот выбор и настройку слотов на C++. Реализация считывает базу и число кандидатов один раз за вызов. Оригинал перечитывает их в цикле, поэтому соответствие при изменении массива во время обхода не установлено. C++ пропускает нулевой указатель кандидата, настройку отсутствующей камеры и запись цвета, если владелец исчез после отбора, тогда как оригинал в этих местах предполагает действительные указатели. Действительность остальных указателей и синхронизация не подтверждены. Промежуточные `double` приближают вычисления x87, но побитовое совпадение и работа в игре не проверялись.

Построитель look-at `0x0071B430` также вызывается при подготовке солнечного контекста. Для него проектная [math::create_look_at_matrix](../src/hyperlib/math.cpp) теперь повторяет порядок оригинала: нормализует направление, строит оба ненормализованных поперечных вектора, нормализует их отдельно и умножает матрицу переноса на базис через импорт D3DX исследованного EXE. Нативная нормализация при точном равенстве длины порогу по `0x009C248C` возвращает `(1, 0, 0)`; это отличается от общего `vector3::normalized`. Для вырожденных входов матрица может быть сингулярной. Промежуточный `double` приближает x87, но побитовое совпадение и поведение в игре не проверены.

Для выбранного кандидата `0x0074A380` берёт матрицу по `[кандидат+0x30]`. Обозначим её перенос `T`, первые три элемента первой строки `F`, а первые три элемента третьей строки `U`. Камера строится через look-at с началом `T + U*k`, целью `(T + F) + U*k` и вектором вверх `U`, где `k` — float по `0x009EA550`. Затем вызывается `camera::set_camera_matrix` с нулевым временем. Запись горизонтального FOV `0x390A` и обнуление части полей зависят от `camera::stop_updating`; near и far устанавливаются в 1 и 100. Значения и порядок промежуточного округления подтверждены статически, игровое поведение не проверялось.

Рядом с настройкой камеры из `[[кандидат+0x40]+0x14E4]` получают четыре байта. `0x0073FA00` записывает младшую тетраду каждого байта как float в массив по `0x00B4BE50 + slot*0x10`, без деления на 15. Тот же упакованный цвет используется при обновлении динамической записи фары. Прямой потребитель массива в исходниках проекта не найден; его связь с параметрами материалов требует дальнейшей проверки. [Локальные записи REA](../.agents/skills/hyperlinked-reconstruction/references/evidence.md).

После `renderer::update_render_views` используйте копию полей соответствующего `render_view`. [effect::set_headlights](../src/hyperlib/renderer/effect.cpp#L1069) передаёт все три массива только при наличии всех трёх параметров эффекта. Для обоих индексов компонент `w` равен нулю, в том числе у позиции.

| Параметр | Значение xyz |
| --- | --- |
| `cavWorldHeadlightPosition` | `camera_position + camera_forward * offset`, где `offset` читается как float из `0x009E8B20` |
| `cavWorldHeadlightDirection` | `camera_forward` из `current_key.direction` |
| `cavWorldHeadlightUpDirection` | `camera_up` из нормализованных `m12, m22, m32` матрицы камеры |

В [IDI_WORLD_FX.fx](../shaders/nfsc/IDI_WORLD_FX.fx#L137) позиция вершины преобразуется через `cmWorldMat`. Шейдер вычитает её из координат проектора в мировом пространстве. Вариант [SM3](../shaders/nfsc/IDI_WORLD_FX.fx#L169) использует оба слота, [SM2](../shaders/nfsc/IDI_WORLD_FX.fx#L294) — первый. Вклад фар в обоих вариантах зависит от `cfFogEnable`. Это пример конкретного материала.

При отсутствии камеры [render_view::update](../src/hyperlib/renderer/targets.cpp#L664) сбрасывает `has_camera`, сохраняя прежние векторы. Загрузка параметров эффекта не проверяет этот флаг. При незаполненном слоте нативная `0x0074A4E0` может оставить указатель камеры ненулевым и записать в её позицию `(-10000, -10000, -10000)`. Поэтому `has_camera` не доказывает, что слот назначен источнику. Флаг активности вида также не доказывает актуальность. Для записи фактических входов шейдера копируйте оба слота с флагами и сохраняйте неопределённость назначения. При отсутствии `view.pinfo` матрицы проекции могут остаться от прежнего обновления. Даже при наличии `pinfo` они могут быть прежними, если вид не участвовал в пересчёте.

Отдельная матрица [cmHeadlight1WVP](../src/hyperlib/renderer/effect.cpp#L304) вычисляется в `set_transforms` для первого слота, когда есть соответствующий параметр и `supported_table_.front().detail_level == 1`. Порядок умножения — `local_to_world * headlight.view_projection_matrix * scale_bias`, где последняя матрица масштабирует xyz на 0,5 и добавляет по 0,5. Вызов ограничен также условием кэша в начале `set_transforms`, поэтому матрица не обязательно обновляется при каждой отрисовке.

В локальном bundle rea-temp/sentinel-xrefs-2026-12-10T19-25-11.656Z.json для каждого sentinel отмечено по шесть прямых xrefs. В функции 0x746230 видны чтения значений по sentinel-адресам и их сравнения. Инструкции 0x746118 и 0x7461F9 — MOV dword ptr [ESI],0xB479D4 и MOV dword ptr [EAX],0xB4CF20: они сохраняют значения sentinel-адресов по адресам, на которые указывают регистры, но bundle не устанавливает, куда именно указывают ESI/EAX и совпадают ли эти адреса с sentinel. Поэтому эти инструкции сами по себе не подтверждают прямую запись в sentinel и не позволяют исключить её. Xrefs не устанавливают insert/remove, ownership или безопасную фазу обхода; косвенные записи могут не отражаться в прямых xrefs. Сводка приведена в [tracked evidence notes](../.agents/skills/hyperlinked-reconstruction/references/evidence.md).

`view::instance::setup_world_light_context` сначала очищает указатель, затем выделяет контекст из frame pool. Если выделение удалось, центр вычисляется из позиции камеры и третьего столбца её view matrix с коэффициентом 10 и добавкой 4 по Z; вызывается setup с world shaper, identity и super rotation, а `local_eye` задаётся через look-at из `sun_info::sun_origin` ([view.cpp:410](../src/hyperlib/renderer/view.cpp#L410)). В текущих исходниках identity передаётся как `inst_trs`: для query light database и world-position shaper берётся её строка переноса (0, 0, 0), тогда как центр около камеры используется в setup envmap ([view.cpp:429](../src/hyperlib/renderer/view.cpp#L429), [light_renderer.cpp:13](../src/hyperlib/renderer/light_renderer.cpp#L13), [light_renderer.cpp:20](../src/hyperlib/renderer/light_renderer.cpp#L20)). В `setup_envmap` вращение `envmap_rotation` обновляется только когда одновременно ненулевые и `camera_trs`, и `center`; дистанция по направлению на камеру берётся как константа `4.0f` по адресу `0x009C2A3C`. Это наблюдение по исходникам, а не подтверждение правильности или поведения оригинала. Этот источник данных отдельно от полей `time_of_day::sun_position` и `sun_direction`; их равенство не установлено. При отсутствии контекста у CarShader используется `world_light_context` вида ([view.cpp:538](../src/hyperlib/renderer/view.cpp#L538)). Указатель относится к frame pool, который сбрасывается в конце `renderer::render`; он может остаться ненулевым, но его нельзя считать действительным после сброса ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp)).

`setup_lights` из четырёх слотов shaper сохраняет только с ненулевым alpha, затем добавляет query hits до общего предела 19 ([lights.hpp:80](../src/hyperlib/assets/lights.hpp#L80), [light_renderer.cpp:143](../src/hyperlib/renderer/light_renderer.cpp#L143)). При заданной матрице объекта направления преобразуются через `invert_rotation`; затем все направления нормализуются независимо от наличия матрицы. Первые четыре записываются столбцами `local_direction`, их RGB — строками `local_color`, а все обработанные вклады идут в harmonics ([light_renderer.cpp:235](../src/hyperlib/renderer/light_renderer.cpp#L235), [light_renderer.cpp:253](../src/hyperlib/renderer/light_renderer.cpp#L253), [light_renderer.cpp:276](../src/hyperlib/renderer/light_renderer.cpp#L276)). `invert_rotation` здесь — транспонирование с обнулением переноса, не общая инверсия масштаба ([math.cpp:1033](../src/hyperlib/math.cpp#L1033)). При `context.type == 0` и изменении адреса контекста `set_light_context` передаёт гармоники и матрицы; `world_renderer` обновляет `cmLocalPositionMatrix` для каждой записи с `context.type == 0`, в том числе при прежнем адресе контекста; поведение native detour не меняется ([effect.cpp:899](../src/hyperlib/renderer/effect.cpp#L899), [world_renderer.cpp:56](../src/hyperlib/renderer/world_renderer.cpp#L56)). Контекст — агрегат для отрисовки: он не сохраняет полный набор исходных источников и не устанавливает физические единицы.

REA/Ghidra-анализ `rea-temp/shaper-assembly.json` для `0x00746A00` показывает, что режимы shaper 2 и 3 записывают `+0` прямо в alpha входной записи (`0x746bd2`), затем перечитывают его (`0x746bd5`) и используют при последовательном умножении `alpha * RGB * 255`. Проверка исходного alpha выполняется до switch: `+0` и `-0` пропускаются, unordered NaN проходит её, после чего sun-режим заменяет alpha на `+0`. Слот учитывается в текущем вызове; направление остаётся нулевым, потому что временный массив направлений обнулён и эти ветви его не заполняют. `vector3::normalized()` также возвращает нулевой вектор для нулевого направления ([math.cpp:146](../src/hyperlib/math.cpp#L146)). C++ повторяет запись, перечитывание alpha и alpha-first вычисление RGB. При конечных каналах цветовой вклад равен нулю; IEEE `0 * NaN/Inf` может дать NaN, а знак нуля от канала сохраняется умножением, поэтому эти результаты намеренно не заменены пропуском или безусловной записью нулевых каналов. Следующий вызов пропускает запись, если её alpha всё ещё равен нулю. Источник и время возможного восстановления alpha не установлены; соответствие основано на статическом анализе, поведение в игре не проверено.

При наличии `base->camera` функция `setup_lights` подменяет переданную `camera_trs` матрицей этой камеры; передача `super_rotation` в setup контекста сама по себе не доказывает, что направления рассчитываются именно из неё ([light_renderer.cpp:127](../src/hyperlib/renderer/light_renderer.cpp#L127)). В harmonics накапливаются активные слоты shaper и принятые query hits; отдельно вычисленный `query.ambience` в этот цикл не добавляется ([light_renderer.cpp:183](../src/hyperlib/renderer/light_renderer.cpp#L183), [light_renderer.cpp:276](../src/hyperlib/renderer/light_renderer.cpp#L276)).

Игровые входы `elSetupLightContext` (0x007472D0) и `elSetupLights` (0x00746A00) используют x86 `__cdecl` и возвращают целое значение. Оба адаптера принимают изменяемый указатель shaper. `elSetupLights` обнуляет alpha в режимах 2 и 3; `elSetupLightContext` доходит до этой подготовки только при ненулевом `inst_trs`. `elSetupLightContext` возвращает 0 без записи при нулевом context или shaper; при допустимых context и shaper он очищает контекст и возвращает 0, если inst_trs равен null, иначе возвращает 1 после подготовки. `elSetupLights` возвращает -1 при нулевом context и 1 после подготовки ([адаптеры](../src/hyperlinked/patches/renderer/light_renderer.cpp)). Эти проверки не устанавливают поддержку остальных недопустимых указателей; вызов должен передать указатель на изменяемую память shaper, необходимые position и матрицу камеры. Контракт основан на статическом анализе оригинала и не проверен в игре.

Для реализации плагина остаётся подтвердить версию EXE и адреса, layout и модель владения, порядок и поток вызовов, актуальность snapshot по видам и источникам, обработку reset/streaming, а затем сравнить полученные данные с реальной сценой в игре. Сборка и игровые проверки при подготовке этого документа не выполнялись.

## Каркас чтения snapshot

Ниже — иллюстрация на типах исходников, **не готовый подключаемый API** и не проверенный в игре код. Её нельзя вызывать произвольно: до применения нужно самостоятельно проверить идентичность EXE, layout и ABI компилятора, доступность памяти, инициализацию и выбрать синхронизированную фазу, в которой данные и списки не меняются. Даже проверки null, счётчиков и ограничение длины не защищают от невалидного или уже освобождённого ненулевого указателя. Показанные лимиты — защитные лимиты примера, не пределы игры; результат может быть неполным. Возврат `false` означает отсутствие полного snapshot; выделение памяти также может выбросить `std::bad_alloc` вместо возврата `false`. Данный каркас не сохраняет указатели на игровые объекты.

```cpp
#include <cstdint>
#include <cstddef>
#include <utility>
#include <vector>
#include <hyperlib/renderer/view.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/assets/lights.hpp>

// Выборка включённых записей без key и section_number для всех динамических пакетов.
// 0x007BEE10 не записывает эти поля, а prepare_car_lights задаёт им нули.
struct DynamicLightSample {
    hyper::light::type type;
    hyper::light::attenuation attenuation;
    hyper::light::shape shape;
    std::uint32_t exclude_key;
    hyper::color32 color;
    hyper::vector3 position;
    float radius;
    hyper::vector3 direction;
    float intensity;
    float far_start, far_end, falloff;
};

struct Snapshot {
    hyper::camera::params camera;  // Значение current_key, не camera*.
    hyper::matrix4x4 view;
    hyper::matrix4x4 projection;
    hyper::matrix4x4 view_projection;
    std::vector<hyper::light::instance> static_lights;
    std::vector<DynamicLightSample> dynamic_lights;
};

bool capture_snapshot(Snapshot& out) {
    static_assert(sizeof(void*) == 4, "Нужен проверенный x86 ABI");
    static_assert(sizeof(hyper::view::instance) == 0x80);
    static_assert(sizeof(hyper::light::instance) == 0x60);

    // 0x00B4AF10 — адрес первого элемента, не pointer-to-pointer
    // и не адрес объекта обёртки hyper::array.
    auto* views = reinterpret_cast<const hyper::view::instance*>(0x00B4AF10);
    const auto& player = views[static_cast<std::uint32_t>(hyper::view_id::player1)];
    if (!player.active || player.camera == nullptr || player.pinfo == nullptr)
        return false;

    Snapshot tmp{};
    tmp.camera = player.camera->current_key;
    tmp.view = player.pinfo->view_matrix;
    tmp.projection = player.pinfo->projection_matrix;
    tmp.view_projection = player.pinfo->view_projection_matrix;

    // Адреса ниже — сами sentinel-списки, не переменные-указатели.
    auto* packs = reinterpret_cast<const hyper::linked_list<hyper::light::pack>*>(0x00B479D4);
    auto* dynamic_packs = reinterpret_cast<const hyper::linked_list<hyper::light::dynamic_pack>*>(0x00B4CF20);
    constexpr std::uint32_t max_packs = 8192;       // Лимиты примера.
    constexpr std::uint32_t max_lights_per_pack = 65536;
    constexpr std::uint32_t max_dynamic_per_pack = 65536;
    constexpr std::size_t max_total_lights = 65536; // Общий предел обоих векторов.
    constexpr std::size_t max_visited_lights = 131072; // Все источники, включая off.
    std::size_t visited_lights = 0;

    std::uint32_t pack_steps = 0;
    for (auto* p = packs->begin(); p != packs->end(); p = p->next()) {
        if (p == nullptr || ++pack_steps > max_packs ||
            p->light_count > max_lights_per_pack ||
            (p->light_count != 0 && p->lights == nullptr))
            return false;
        for (std::uint32_t i = 0; i < p->light_count; ++i) {
            if (++visited_lights > max_visited_lights)
                return false;
            const auto& light = p->lights[i];
            if (light.state == hyper::light::state::on) {
                if (tmp.static_lights.size() + tmp.dynamic_lights.size() >= max_total_lights)
                    return false;
                tmp.static_lights.push_back(light);
            }
        }
    }

    pack_steps = 0;
    for (auto* p = dynamic_packs->begin(); p != dynamic_packs->end(); p = p->next()) {
        if (p == nullptr || ++pack_steps > max_packs)
            return false;
        if (!p->enabled)
            continue;
        std::uint32_t light_steps = 0;
        for (auto* light = p->lights.begin(); light != p->lights.end(); light = light->next()) {
            if (light == nullptr || ++light_steps > max_dynamic_per_pack)
                return false;
            if (++visited_lights > max_visited_lights)
                return false;
            if (light->state == hyper::light::state::on) {
                if (tmp.static_lights.size() + tmp.dynamic_lights.size() >= max_total_lights)
                    return false;
                tmp.dynamic_lights.push_back({
                    light->type, light->attenuation, light->shape, light->exclude_key,
                    light->color, light->position, light->radius, light->direction,
                    light->intensity, light->far_start, light->far_end, light->falloff
                });
            }
        }
    }
    out = std::move(tmp);
    return true;
}
```

Пример выбирает включённые источники из текущих пакетов и не повторяет фильтрацию движка по области, радиусу и типу; это не подтверждение полноты света сцены. Определения и обход sentinel-списка: [linked_list.hpp:78](../src/hyperlib/linked_list.hpp#L78), состав пакетов и множественное наследование dynamic: [lights.hpp:65](../src/hyperlib/assets/lights.hpp#L65), [lights.hpp:115](../src/hyperlib/assets/lights.hpp#L115). Встраивание заголовков в отдельный плагин требует самостоятельной проверки их зависимостей и инициализации; каркас не проверялся компиляцией.
