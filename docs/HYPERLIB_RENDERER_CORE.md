# Ядро рендерера hyperlib: `anim_scene` … `light_renderer`

Этот документ описывает 25 файлов (`*.cpp`/`*.hpp`) каталога `src/hyperlib/renderer` в диапазоне от `anim_scene` до `light_renderer` включительно. Он опирается только на текущий исходник проекта; всё, что исходник не устанавливает, помечено как unknown. Проект реконструирует игру Need for Speed: Carbon и использует абсолютные адреса 32-битного процесса как опору для глобальных переменных и нативных вызовов; это не публичный API и не доказательство совместимости с конкретной сборкой EXE. Общий контекст камеры, видов, освещения и порядка кадра см. в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md).

## Назначение

Диапазон охватывает базовые слои рендера: тонкие обёртки над нативными функциями (`anim_scene`, `face_pixelation`), камеру и её производные ключи (`camera`), отсечение статической сцены (`culling`), управление Direct3D-устройством и состоянием (`directx`), систему эффектов/шейдеров (`effect`), depth of field (`depth_of_field`), фронтенд-пулы и вершины (`fe_renderer`), пул и отрисовку бликов (`flare_renderer`), туман (`fog_renderer`), гамму (`gamma`), источники света и irradiance-контекст (`light_renderer`), а также общие перечисления (`enums`).

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
|---|---|---|
| [anim_scene.hpp](../src/hyperlib/renderer/anim_scene.hpp) | Объявление обёртки анимационной сцены | `class anim_scene final`, `static void render(const view::instance&, std::uint32_t)` |
| [anim_scene.cpp](../src/hyperlib/renderer/anim_scene.cpp) | Вызов нативной функции | `anim_scene::render` → `0x00456070` (`__cdecl`) |
| [camera.hpp](../src/hyperlib/renderer/camera.hpp) | Камера, якорь и mover | `camera::params`, `camera`, `camera_anchor`, `camera_mover`, `anchor_car_class` |
| [camera.cpp](../src/hyperlib/renderer/camera.cpp) | Матрица камеры и velocity-ключи | `camera::camera`, `set_camera_matrix`, `get_right_vector`, `get_up_vector`, `get_forward_vector` |
| [culling.hpp](../src/hyperlib/renderer/culling.hpp) | Инфо-структуры и флаги отсечения | `scenery_draw_info`, `scenery_cull_info`, `prepass_flags`, `grand_scenery_cull_info` |
| [culling.cpp](../src/hyperlib/renderer/culling.cpp) | Отсечение сцены по видам, LOD и бликам | `setup_world_culling`, `cull_view`, `tree_cull`, `draw_a_scenery`, `commit_scenery`, `commit_flares` |
| [depth_of_field.hpp](../src/hyperlib/renderer/depth_of_field.hpp) | Синглтон DOF и переопределения | `class depth_of_field`, `instance`, `override_focal_distance`, `override_dof_value` |
| [depth_of_field.cpp](../src/hyperlib/renderer/depth_of_field.cpp) | Текстура DOF, downscale и blur | `depth_of_field::active`, `update`, `ctor`, `dtor` |
| [directx.hpp](../src/hyperlib/renderer/directx.hpp) | Статический доступ к D3D-устройству и глобальным параметрам | `class directx`, `device()`, `query()`, `present`, `device_caps`, `resolution_x/y` |
| [directx.cpp](../src/hyperlib/renderer/directx.cpp) | Фильтры, present-параметры, сброс состояний | `get_mag_filter`, `create_d3d_present_params`, `reset_rendering_states`, `set_alpha_render_state`, `fill_with_color` |
| [effect.hpp](../src/hyperlib/renderer/effect.hpp) | Система эффектов и шейдеров | `shader_type`, `parameter_type`, `effect`, подклассы `effect_*`, `shader_lib` |
| [effect.cpp](../src/hyperlib/renderer/effect.cpp) | Загрузка/инициализация эффектов и их жизненный цикл | `effect::initialize`, `set_transforms`, `set_light_context`, `set_current_pass`, `shader_lib::init/close/reinit` |
| [enums.hpp](../src/hyperlib/renderer/enums.hpp) | Общие перечисления рендера | `model_lod`, `visible_state`, `view_mode`, `render_target_id`, `view_id`, `camera_mover_types`, `draw_flags` |
| [face_pixelation.hpp](../src/hyperlib/renderer/face_pixelation.hpp) | Состояние пикселизации лица | `class face_pixelation`, `enabled`, `world_pos`, `screen_scale_x/y` |
| [face_pixelation.cpp](../src/hyperlib/renderer/face_pixelation.cpp) | Экранная позиция и нативная отрисовка | `update`, `render` → `0x00722FC0` |
| [fe_renderer.hpp](../src/hyperlib/renderer/fe_renderer.hpp) | Фронтенд-вершины и пулы | `prelit_vertex`, `prelit_pool`, `fe_renderer` |
| [fe_renderer.cpp](../src/hyperlib/renderer/fe_renderer.cpp) | Отрисовка prelit и вершинный буфер | `prelit_pool::render`, `prelit_pool::ctor`, `fe_renderer::fe_renderer` |
| [flare_renderer.hpp](../src/hyperlib/renderer/flare_renderer.hpp) | Пул бликов и их параметры | `flare_vertex`, `flare_renderer`, статические пулы/маски |
| [flare_renderer.cpp](../src/hyperlib/renderer/flare_renderer.cpp) | Сбор, выбор и отрисовка бликов | `submit_flare`, `submit_pool_flares`, `submit_world_flares`, `commit`, `render` |
| [fog_renderer.hpp](../src/hyperlib/renderer/fog_renderer.hpp) | Параметры и запрос тумана | `fog_renderer::params`, `fog_renderer::query` |
| [fog_renderer.cpp](../src/hyperlib/renderer/fog_renderer.cpp) | Реконструкция расчёта и применение тумана | `query::calculate_fog`, `assign_parameters`, `apply_parameters` |
| [gamma.hpp](../src/hyperlib/renderer/gamma.hpp) | Гамма-рампа | `class gamma`, `instance`, `sf_gamma` |
| [gamma.cpp](../src/hyperlib/renderer/gamma.cpp) | Построение и установка рампы | `build_ramp`, `set_brightness`, `set_brightness_level` |
| [light_renderer.hpp](../src/hyperlib/renderer/light_renderer.hpp) | Запрос источников и irradiance | `light_renderer::query`, `query_helper`, `irradiance`, `setup_lights`, `query_light_database` |
| [light_renderer.cpp](../src/hyperlib/renderer/light_renderer.cpp) | Реализация светового контекста и гармоник | `setup_light_context`, `setup_envmap`, `setup_lights`, `query_light_database`, `update_irradiance`, `transform_irradiance` |

## Контракты и инварианты

### Размеры и layouts

Проект проверяет размеры через `ASSERT_SIZE`; это статические ожидания компилятора, а не доказательство layout конкретной x86-сборки.

- Камера: `camera::params` = `0xF0`, `camera` = `0x2F0`, `camera_anchor` = `0xF0`, `camera_mover` = `0x8C` ([camera.hpp](../src/hyperlib/renderer/camera.hpp)). `params` содержит `view_matrix`, `position`, `direction`, `target`, шумовые векторы, `fade_color`, `target_distance`, `focal_distance`, `depth_of_field`, `dof_falloff`, `dof_max_intensity`, `near_clip`, `far_clip`, `lb_height`, `sim_time_multiplier` и `std::uint16_t horizontal_fov`. `camera` хранит `current_key`, `previous_key`, `velocity_key`, `clear_velocity`, тайминги, `render_dash` и `noise_intensity`.
- Отсечение: `scenery_draw_info` = `0x0C`, `scenery_cull_info` = `0x50` ([culling.hpp](../src/hyperlib/renderer/culling.hpp)). `grand_scenery_cull_info` содержит `scenery_cull_infos[12]`, `cull_info_count` и указатели `first_draw_info`/`current_draw_info`/`top_draw_info`.
- Эффекты: `effect::parameter` = `0x28`, `technique` = `0x18`, `table` = `0x10`, `param_index_pair` = `0x08`, `stream_channel` = `0x08`, `input` = `0x90`, `effect` = `0x1788` ([effect.hpp](../src/hyperlib/renderer/effect.hpp)).
- Туман: `fog_renderer::params` = `0x2C` ([fog_renderer.hpp](../src/hyperlib/renderer/fog_renderer.hpp)).
- Гамма: `gamma` = `0x602` ([gamma.hpp](../src/hyperlib/renderer/gamma.hpp)).
- Свет: `light_renderer::query` = `0xD0`, `query_helper` = `0xD0`, `irradiance` = `0xA0`; отдельно `static_assert(sizeof(irradiance) == sizeof(light::context::dynamic::harmonics))` ([light_renderer.hpp](../src/hyperlib/renderer/light_renderer.hpp)).
- Фронтенд: `prelit_vertex` = `0x18`, `prelit_pool::poly` = `0x60`, `prelit_pool` = `0x20` ([fe_renderer.hpp](../src/hyperlib/renderer/fe_renderer.hpp)).
- Блики: `flare_vertex` = `0x2C`, `flare_renderer::poly` = `0xB0`, `flare_renderer` = `0x28` ([flare_renderer.hpp](../src/hyperlib/renderer/flare_renderer.hpp)).
- В `anim_scene`, `directx`, `depth_of_field`, `enums`, `face_pixelation` нет `ASSERT_SIZE`.

### Камера

`camera::set_camera_matrix` копирует `current_key` в `previous_key` только если `camera::stop_updating` (глобал по `0x00A888D8`) ложен. Матрица берётся либо из аргумента, либо из `trolli::instance.camera_matrix` при `use_matrix` и разрешённой коммуникации; в последнем случае строка переноса масштабируется на `0.01`, а `m44` принудительно равен `1` ([camera.cpp](../src/hyperlib/renderer/camera.cpp)). Позиция вычисляется как отрицательное преобразование строки переноса, направление нормализуется из третьей строки транспонированной матрицы, `target = position + direction * target_distance`. При `clear_velocity` сбрасывается флаг, `elapsed_time` становится `1.0`, и `previous_key` снова приравнивается к `current_key`. `velocity_key` считается как разность `current`/`previous`, делённая на `elapsed_time`, по полям позиции, направления, цели, шумов, `fade_color`, дистанций, DOF, клипов, `lb_height`, `sim_time_multiplier` и `horizontal_fov`. `horizontal_fov` — 16-битная доля оборота; значение по умолчанию `0x36FB` подписано как 77.316 градуса.

`get_right_vector` и `get_up_vector` берут столбцы `view_matrix` и нормализуют их; `get_forward_vector` возвращает `direction` без нормализации.

### Отсечение сцены

`setup_world_culling` сбрасывает `cull_info_count`, проверяет `world_renderer::draw_world` и состояние `game_flow`, затем добавляет виды `player1..player1_rvm`, env-виды, при необходимости отражение и PIP. Для каждого вида `setup_scenery_cull_info` добавляет флаги по `view.id`, режиму двух экранов и состоянию гонки/свободной езды ([culling.cpp](../src/hyperlib/renderer/culling.cpp)).

В [culling.cpp](../src/hyperlib/renderer/culling.cpp) функция `do_culling` (`007A4BA0`) обрабатывает виды в три прохода. Сначала она фиксирует положение, направление, пикселизацию и номер ячейки. Затем каждый вид получает диапазон в общей очереди `[00B5A4F0, 00B68F50)`. В конце к `00B69BFC` прибавляется сумма ключей моделей и контрольных сумм ненулевых матриц. Перед чтением `model->key` снимаются два младших бита состояния видимости. Для матрицы `0046CAD0` обрабатывает 64 байта и байт длины с таблицей `009C6268`. Назначение накопителя за пределами этого прохода не установлено.

**Предварительное отсечение.** Режим 0 по адресу `00A72C28` и виды теней отключают фильтр. Режим 2 пропускает первые 15 кадров каждого цикла из 61 по `real_time_frames`. Для прочих режимов положительное значение `00B69BF0` отключает фильтр. В режиме 3 дополнительно сравнивается длина `velocity_key.position.xyz` с порогом `00B71438`. При равенстве фильтр остаётся включённым.

Координаты X и Y усекаются к нулю до сдвига на пять бит. Установленный бит глобальной сетки 128 × 128 по `00B690C8` запрещает фильтрацию в этой ячейке. Иначе младшие пять бит каждой координаты сетки задают номер от 0 до 1023. Установленный бит записи `preculler_infos` исключает объект до проверки AABB. [Загрузчик](../src/hyperlib/assets/scenery.cpp) начинает с пустого диапазона и привязывает его к чанку `34107`. Без чанка или с недопустимым индексом C++ продолжает обычное отсечение. EXE при активном фильтре доверяет индексу.

**Секции.** `007A4900` выбирает зону по текущей камере. Виды теней используют камеру соответствующего игрока. Только исходный вид `player1` публикует номер зоны либо `0xFFFFFFFF`. При известной зоне идут загруженные секции 2600–2699, затем загруженные записи списка видимости в исходном порядке, включая повторы. Вне зоны берутся пакеты из `scenery::pack::list` с остатком номера от деления на 100 меньше 10. Для корректных номеров используется поле проекта `uint16_t`. В EXE эта последняя проверка читает знаковое DWORD с +0C, смысл двух старших байтов не установлен.

В нечётных группах по пять кадров для первого игрока `0079A850` переключает выбранную секцию `00B69BD4` и при необходимости её LOD. Первое совпадение заменяется на `FFFF`, отсутствующий номер записывается циклически. Проект принимает положительные номера до 32767 и ограничивает обход 128 слотами даже после переноса на начало. `007A4B30` пропускает пустые записи и пакеты без дерева. Прежний плоский обход таких пакетов удалён, что может повлиять на пользовательские ресурсы. Проект также проверяет длину дерева и границы таблицы секций. Стек `tree_cull` в C++ вмещает 512 элементов.

**Выбор модели.** `0079FA60` отбрасывает размеры до одного пикселя включительно перед поправкой `visible_further` (+10). Пороги отражений и зеркала равны 32, разделённого экрана 23, обычного вида 18. Ниже этих порогов возможны блики без модели. При знаковом числе полигонов модели A от 40, расстоянии от 25 и отношении размера к плотности ниже 8,7 выбирается C. Плотность ограничена снизу шестью. В остальных случаях обычного вида A выбирается только для `world_detail` 2 или 3. Фаза ветра сохраняет знак остатка, например при `m41 = −1` получается −60°. При наличии модели без `solid` очередь всё равно получает её ключ. Потребители `00558AA0`, `00729320` и `0073A4B0` проверяют `solid` отдельно. Проект проверяет ёмкость до выделения матрицы кадра. В EXE для неединичного преобразования выделение предшествует проверке лимита. Блики ограничены дистанцией 500 для основных видов игроков и 100 для остальных разрешённых видов.

`stuff_scenery` читает `view.camera->current_key` без проверки на null и обходит записи `first_draw_info..current_draw_info`; для освещённых моделей ближе `150` единиц он выделяет `light::context::dynamic` из `frame_pool` и вызывает `light_renderer::setup_light_context`, иначе использует `view.world_light_context`. Это контракт: `view.camera` и `view.world_light_context` должны быть валидны в момент вызова.

### Узлы видимости и блики маркеров

В `0079FDB0` поле `tree_node+0C` читается как знаковое 16-битное число. При нуле или отрицательном значении узел не содержит доступных потомков. Отрицательный индекс потомка указывает на другой узел, неотрицательный сразу передаётся в `0079FA60` как индекс объекта. Состояние видимости наследуется, повторная проверка AABB нужна при частичном пересечении. В проекте сохранён стек на 512 записей. В выгрузке видны 64 указателя и 64 байта состояния. Оба пути предполагают корректное дерево и не более десяти дочерних записей в узле.

Функция `0079A910` проверяет маркеры модели C. При отсутствии модели кэшируется отрицательный ответ. При наличии модели без `solid` возможна повторная попытка. В [geometry::model::next_position_marker](../src/hyperlib/assets/geometry.cpp) (`0055C0F0`) при наличии solid и массива ненулевой счётчик разрешает первый маркер, затем граница рассчитывается из знакового байта. Для продолжения беззнаковый адрес должен лежать от начала массива включительно до адреса последнего элемента исключительно. Шаг равен 0x50, проверка выравнивания отсутствует. При значении 128 и обычном адресе массива обрабатывается только первая запись. Наличие таких ресурсов не установлено.

В `0079A960` вызов `0073A2F0` отмечает вид до фильтрации. Оба вида отражения проверяют бит первого игрока, тогда как каждый игрок проверяет бит собственного отражения. Маски создаваемых бликов игроков равны `52h` и `A4h`. В конце кадра `renderer::update_animations` вызывает `flare_renderer::reset`, который очищает маску и счётчик. Записи в пуле переиспользуются.

В `0079AAB5` маркер получает W = 1 перед преобразованием через `0070E060`. Для принятого блика 12 байтов XYZ участвуют в накоплении по адресу `00B69C00`. Для слишком далёкого блика последний слот возвращается до этой операции. При положительной влажности дороги перемещение сбрасывает высоту отражения в 999. Направление задают исходные параметры `iparam` от 3 до 5 либо `fparam == 8.0f`. Например, 8,5 даёт тип `generic_8`, но само по себе не включает направленность. Нулевое смещение в XY даёт направление (1, 0, 0) по `0046F690`. Проект сохраняет цвет маркера и локальный пул на 1000 записей. В исследуемом EXE `0073A120` отказывает при 300 и увеличивает счётчик отказов, а `0079A960` не записывает цвет.

### Отбор бликов из пула и сброс

Вход `007507D0` пропускает весь пул при ненулевом DWORD `00B42F1C`. Горизонтальный масштаб зависит от длины XYZ скорости камеры. Из скорости вычитают 30, умножают на 0,02, ограничивают диапазоном от 0 до 1 и возводят в квадрат. Компонента W не участвует.

* Красный мигающий блик читает канал 0, зелёный канал 2. Для янтарного и `generic_8` берётся модуль остатка от деления усечённого X на 4. При X = −3,7 получается канал 3. Виды glow исключают все четыре типа и оба дорожных отражателя.
* При нуле в `00A6C08C` два дополнительных фильтра отключены. Иначе `generic_2` требует ненулевого DWORD `00B42F04`. Для красного отражателя последовательно читаются drift, checkpoint, режим гонки и погоня. Погоня разрешает показ независимо от режима. Без неё требуется активная гонка вне drift и checkpoint.
* Для солнца до проверки маски вида запрашивается интенсивность первого игрока. Тоннель или эстакада (DWORD по `rain+23C/240`) дают ноль. В остальных случаях берётся единица минус облачность, а при отсутствии объекта дождя единица. Отражения, зеркало и грани окружения используют результат. Обычный вид передаёт единицу. Цвет маркера остаётся расширением проекта, в EXE подмена цвета отключена.

`0073A170` при первом входе ставит флаг `B4CF94`, привязывает пять ключей из `A6B990` к узлам `B4BD10` через `0055DF50` и задаёт поля 300 записей с шагом 0x30. Проектный детур инициализирует 1000 собственных записей. Постоянные узлы EXE он не создаёт. `0073A120` при счётчике ровно 300 увеличивает число отказов `B42EF8` и возвращает ноль. В остальных случаях пишет маску в `B42988`, возвращает адрес слота от `B43830` и увеличивает счётчик. При 300 занятых слотах проектный `get_next_flare` ещё выдаёт запись. Предел проекта равен 1000. В `culling.cpp` отказ пропускает маркер, а превышение дистанции после успешного резервирования возвращает слот.

`0073A1F0` (`ev_c0439a85...`, `0x73A1F0..0x73A2EB`, 252 байта, 55 инструкций) сначала обновляет все четыре таймера от `00B4CF98`, затем инвертирует DWORD каналов `00B42F08` только при строго упорядоченном превышении 0,5 / 0,4 / 0,45 / 0,33 секунды: `FCOMP` + `FNSTSW AX; TEST AH,0x41; JNZ` пропускает меньшие, равные и unordered (NaN). Первый канал сравнивает сумму из регистра x87 до повторной загрузки float, каналы 1–3 — перезагруженный округлённый float. C++ в `flare_renderer::reset` использует `long double` (в MSVC имеет ту же точность, что и double, включая x86); кодогенерация, спиллы, побитовое совпадение и поведение в игре не проверялись. Отказ при заполнении пула увеличивает `00B42EF8`. Сброс очищает этот счётчик, исходные счётчик и маску `00B42EFC/00B42F00` и отдельно состояние расширенного пула. Вызов `007A06CA` резервирует исходный слот, достижимость его владельца `007A0660` не установлена.

### Учёт отправленных моделей

После возврата из `view.render` путь `0079B2ED → 0073A4B0` пропускает модель без solid. Иначе он увеличивает элемент `00B42960` и прибавляет знаковое 16-битное число полигонов к элементу `00B42E48`. Значение `FFFF` уменьшает сумму на единицу по модулю 2³². Группа 3 объединяет грани окружения, 5 — отражения игроков, 6 — зеркало, 4 — остальные виды. Это учёт отправки, успех вывода на экран не проверяется.

EXE перечитывает модель из `00B69C04`, C++ сохраняет локальный указатель. Повторный вход во время отрисовки не подтверждён. Функция `0073A4E0` очищает по десять элементов обоих массивов. Вызывающий код не установлен, поэтому интерпретировать суммы как показатели одного кадра пока нельзя.

### Эффекты и шейдеры

`effect` индексирует `params_` значением `parameter_type`; `has_parameter` проверяет ненулевой handle. `set_transforms` кеширует последнюю матрицу, эффект и `view_id`, при изменении выставляет view/projection, `cmWorldMat`, `WorldViewProj` (или `D3DTS_WORLDMATRIX` для неактивного эффекта), локальные eye/light-векторы, transpose-матрицу и WVP фары. `set_light_context` применяет гармоники и матрицы контекста только при `context.type == 0` и смене адреса контекста. `set_texture_maps` сравнивает биты состояния и указатели текстур, после чего выставляет cull mode, diffuse/aux-текстуры, анимацию и `cfFogEnable`. `initialize` строит `D3DVERTEXELEMENT9` из `input->channels`, создаёт vertex declaration, загружает эффект, валидирует техники и заполняет `supported_table_`/`low_lod_technique_number_`; для NVIDIA (`VendorId == 4318`) с PS ниже `3_0` и определёнными `DeviceId` максимум detail понижается до `1`. `reinitialize` обнуляет `params_`, сбрасывает кеши и заново инициализирует эффект. `set_current_pass` делает эффект текущим, вызывает `start()`, `Begin`/`BeginPass`. `shader_lib::init` заполняет `effect_param_list`, сортирует его по ключу и размещает все `effect_*` через `memory::allocate`; `close` уничтожает их через `memory::destroy`.

В исследованном x86 EXE `0x00730250` принимает эффект через `ECX` и порог через стек, возвращаясь с `RET 4`. Инструкции сравнивают уровень записи с порогом как знаковые 32-битные значения и распределяют её между двумя таблицами. Проект повторяет знаковое сравнение, сохраняя существующие типы полей и ABI; достижимость отрицательного порога в игре не установлена. Для диапазона из 2–28 техник предварительный этап нативной сортировки не переставляет записи, а `0x007288F0` упорядочивает их по знаковому уровню по убыванию и разворачивает порядок равных ключей. Проект воспроизводит эту перестановку читаемой сортировкой вставками. Для одной записи рассмотренные вспомогательные этапы не меняют элементы.

При числе техник больше 28 `0072EF40` задаёт глубину 2⌊log₂ N⌋. В `0072DE90` опорным служит медианный уровень первой, средней и последней записей. Левый проход `0072C690` ищет строго меньший уровень, правый — строго больший. После обменов сначала обрабатывается правая часть. При нулевой глубине даже короткий остаток проходит через минимальную кучу `0072C700`. При равенстве детей вниз выбирается левый, при подъёме сохранённая запись проходит и через равного родителя. Затем `007288F0` сортирует первые 28 записей, а `00728A70` вставляет хвост перед равными уровнями.

C++ сначала переставляет указатели. Если любой поиск покидает свой поддиапазон или вставка хвоста требует чтения до начала таблицы, применяется `stable_sort` к исходной последовательности. Например, для 29 одинаковых уровней левый проход не находит меньшего. Даже если соседняя запись существует, порядок EXE за этой границей не гарантируется. При успехе имена и индексы переносятся через живые элементы временного вектора. Указатели, ранее возвращённые `find_techique`, после перераспределения нельзя считать ссылками на прежние техники. Выделение памяти и обработка исключений с EXE полностью не сопоставлены.

Если поддерживаемая таблица пуста, исследованный нативный `0x00723600` при выборе техники без указанного имени и без доступной low-LOD техники читает первый элемент без проверки. Проект проверяет пустоту и направляет этот случай в существующую ветку отсутствующей техники с индексом `-1`; `set_transforms` также пропускает обращение к первому элементу и установку матрицы фары при пустой таблице. Например, отрицательный порог может оставить таблицу пустой; его достижимость в игре неизвестна. Ветка отсутствующей техники выводит сообщение, но продолжает вызовы D3DX, результаты которых не проверяются: `set_current_pass` вызывает `Begin`/`BeginPass`, а вызывающий код затем продолжает рисование и вызывает `finalize`. Полноценная обработка отказа и безопасная политика пропуска отрисовки требуют согласованного изменения вызывающего кода и отдельного исследования.

### Свет

`setup_lights` принимает до 19 вкладов: shaper-слоты с ненулевой alpha плюс результаты `query_light_database` в оставшихся слотах. Направления нормализуются, первые четыре записываются столбцами `local_direction`, их RGB — строками `local_color`, все вклады накапливаются в `harmonics` через `update_irradiance`. `query_light_database` собирает до 10 неамбиентных источников из статических пакетов через AABB-дерево. Затем включённые `light::dynamic_pack` могут дополнить результат до общей ёмкости 24. Поле `enabled` читается целиком как 32-битное число. Вложенный обход заканчивается на головном узле или нулевой ссылке. Ambient-источники агрегируются в `query_helper`, а omni/spot/spot_headlight попадают в `query.lights`. `normalize_irradiance` и `transform_irradiance` работают с 10 коэффициентами по 4 компонентам. `setup_envmap` использует дистанцию `4.0f` и обновляет `envmap_rotation` только когда одновременно ненулевые `camera_trs` и `center`. `setup_lights` разыменовывает `camera_trs` после возможной подмены из `base->camera`; контракт требует ненулевой указатель.

[Фильтр одного источника](../src/hyperlib/renderer/light_renderer.cpp#L384) принимает включённую запись внутри радиуса либо при ненулевом 32-битном флаге `0x00B42EE0`. Влияние после `far_start` убывает линейно по квадрату расстояния до границы `radius`. Значение `far_end` в этой формуле не используется. Для ambient с затуханием far вклад засчитывается при превышении порога из `0x009C248C`. Когда 24 места заняты, следующие подходящие omni увеличивают счётчик `0x00B4CF90`, а spot и spot_headlight — `0x00B4CF8C`. Период сброса этих счётчиков не установлен.

### Порядок внутри кадра и владение

- `flare_renderer::reset` очищает маску видов и счётчик активных бликов; `culling` коммитит блики в пул; `submit_pool_flares`/`submit_world_flares`/`submit_car_flares` отбирают их; `render` отрисовывает через `effect_particles` и опционально streak-проход. Порядок за пределами этих функций (кто и когда их вызывает) в исходниках диапазона не установлен; общий порядок кадра описан в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md).
- `depth_of_field::update` выполняется только при `active(view_id::player1)`; параметр `split_screen` не используется в теле функции (наблюдение по исходнику).
- `culling` и `light_renderer` выделяют объекты из `frame_pool`; такие указатели действительны только до сброса пула. Проектная документация связывает сброс с концом `renderer::render` ([RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md)).
- D3D-ресурсы создаются в конструкторах и освобождаются в деструкторах (`depth_of_field::texture_`, `fe_renderer::vertex_buffer_`, эффекты `effect_` и `vertex_decl_`). `shader_lib` предоставляет `lose_device`, `reconnect_device`, `release`, `reset`, `reinit` для потери/восстановления устройства.

## Нативные адреса и мосты; что реконструировано

Прямые нативные вызовы в диапазоне:

- `anim_scene::render` вызывает `0x00456070` с сигнатурой `void(__cdecl*)(const view::instance&, std::uint32_t)` ([anim_scene.cpp](../src/hyperlib/renderer/anim_scene.cpp)).
- `face_pixelation::render` вызывает `0x00722FC0` с сигнатурой `void(__cdecl*)(view::base*, ::IDirect3DTexture9*)` ([face_pixelation.cpp](../src/hyperlib/renderer/face_pixelation.cpp)).
- `fog_renderer::query::calculate_fog` реконструирует нативную `FUN_007D1F50`; в комментариях исходника указаны вызовы `0x007C8130` (distance-blend capture с порогом `50.0`), `0x0083F110` (zone/index selector, `__thiscall`) и `0x0087EAC0` (float-to-int для упаковки цвета) ([fog_renderer.cpp](../src/hyperlib/renderer/fog_renderer.cpp)).

Остальные файлы диапазона — C++-реконструкция логики, а не вызовы нативных функций. Глобальные данные привязаны к абсолютным адресам `reinterpret_cast`:

- `camera`: `stop_updating` = `0x00A888D8`.
- `directx`: устройство `0x00AB0ABC`, query `0x00AB0AC4`, `resolution_x/y` `0x00AB0AC8`/`0x00AB0ACC`, `is_windowed` `0x00AB0AD4`, `window` `0x00AB0AD8`, `window_rect` `0x00AB04C0`, `client_rect` `0x00AAF540`, `present` `0x00AB06FC`, `adapter` `0x00AAFEB0`, `device_caps` `0x00AB0348`, `use_16bit_depth` `0x00AB0A54`, `last_textures_used` `0x00AB0BC8`, `dword_00AB0AEC`.
- `depth_of_field`: `instance` `0x00AB2140`, `override_focal_distance` `0x00AB0B54`, `override_dof_value` `0x00AB0B58`.
- `effect`: `current_effect_` `0x00AB0BA4`, `last_submitted_effect_` `0x00B1F2E4`, `last_submitted_matrix_` `0x00B1F2E8`, `last_submitted_view_id_` `0x00A651A4`, `last_submitted_draw_flags_` `0x00AB0B88`, `last_submitted_render_state_` `0x00B1DB70`, карты `0x00B1DB78..0x00B1DB88`; `shader_lib::effect_param_list` `0x00B43150`, `effects_` `0x00B1F660`, `inputs_` `0x00A64008`, `effect_pool` `0x00AB0B84`; синглтоны `effect_*` от `0x00B42FB8` до `0x00B43028`.
- `face_pixelation`: `enabled` `0x00B74D94`, `world_pos` `0x00B779A0`, `screen_scale_x` `0x009E9B68`, `screen_scale_y` `0x009E8F84`.
- `fe_renderer`: `prelit_pool::instance` `0x00B437A8`, `fe_renderer::instance` `0x00B43044`.
- `flare_renderer`: `instance` `0x00B4CF28`, `flare_pool_off` `0x00B42F1C`, `draw_light_flares` `0x00A6C088`, `flare_params_` `0x00A6BF88`.
- `fog_renderer`: `params::instance` `0x00B4295C`, `query::instance` `0x00B74210`; внутри `calculate_fog` также `0x00A99BBC`, `0x00B74D64`, `0x00BBAA8C`, `0x00A72C58..0x00A72C88`, `0x00B69C48`, `0x00A798E4..0x00A79AF4`, `0x00B74D68`.
- `gamma`: `instance` `0x00B42F2C`, `sf_gamma` `0x00B43078`.
- `light_renderer`: флаги `0x00B42EE0`, `0x00B42EE4`, `0x00B42EC0`, `0x00A6B918`, масштабы `0x00A6B914`, `0x00A6B91C`, `default_spec_power` `0x00A6C224`, `default_ingame_light_y` `0x00A650E0`, `default_ingame_light_w` `0x007497CE`, `ingame_envmap_pull_amount` `0x00A6C228`, `frontend_envmap_pull_amount` `0x00B43030`, `ingame_light_params` `0x00A6C204`, `frontend_light_params` `0x00A6C214`.

Многие имена глобальных переменных в исходнике не установлены и заменены адресом или именем вида `dword_00AB0AEC`; это следует считать unknown, а не семантическим именем.

## Владение, время жизни и потоки

- Все `instance`-ссылки указывают в память игры; это локальные C++-обёртки, сконструированные на адресах, а не доказанные экспорты DLL. Их `ctor`/`dtor`-хелперы (`depth_of_field`, `fe_renderer`, `prelit_pool`, `flare_renderer`) выполняют placement-new/явный вызов деструктора.
- `shader_lib::init` размещает эффекты через `memory::allocate`, `shader_lib::close` освобождает их через `memory::destroy`. Эффекты владеют `ID3DXEffect` и `IDirect3DVertexDeclaration9`, освобождаемыми в `effect::~effect`.
- `depth_of_field::texture_` и `fe_renderer::vertex_buffer_` создаются через устройство и освобождаются в деструкторах. `gamma` хранит `D3DGAMMARAMP` внутри объекта размером `0x602`.
- `flare_renderer` хранит статические массивы `flare_pool_[1000]`, `flare_bits_[1000]`, маски `bitset<view_id::count>`, параметры `flare_params_` и счётчики; `init` инициализирует пул один раз по флагу `flare_pool_inited_`. `ctor` создаёт `poly_manager` с `0x80` бликами, тогда как пул `flare_pool_` содержит 1000 элементов; причина расхождения в исходнике не объяснена (unknown).
- `culling` использует фиксированную арену `scenery_draw_info` по адресам `0x00B5A4F0`/`0x00B68F50` и `frame_pool` для матриц и световых контекстов; после сброса пула или нового прохода сырые указатели недействительны.
- Ни один файл диапазона не устанавливает потокобезопасность. Все глобальные состояния изменяемы, кеши (`last_submitted_*`, `last_used_*`) общие для всех эффектов, а `frame_pool` предполагает последовательный доступ. Реальная привязка к потоку и допустимые точки синхронизации остаются unknown.

## Нерешённое

- Точная версия EXE, базовый адрес и применимость абсолютных адресов к конкретной сборке; в исходнике это не доказывается.
- Семантика нативных функций `0x00456070` (`anim_scene::render`) и `0x00722FC0` (`face_pixelation::render`) за пределами их сигнатур.
- Точное поведение `calculate_fog` для параметра `bool unknown` и полное соответствие реконструкции нативной `FUN_007D1F50`.
- Значение и владельцы глобалов, названных только адресами, особенно в `fog_renderer` и `directx`.
- Соответствие layout структур (`camera`, `effect`, `light_renderer::query`, `gamma` и др.) фактической x86-сборке; `ASSERT_SIZE` проверяет только ожидания компилятора.
- Порядок вызова модулей в кадре, точки синхронизации и потоковая модель; см. также [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md).
- Время жизни указателей из `frame_pool` после сброса пула и допустимость их сохранения между проходами.
- Расхождение ёмкости пула бликов (`0x80` в `poly_manager` против 1000 в `flare_pool_`).
- Использование `split_screen` в `depth_of_field::update` (параметр присутствует, но не читается).
- Семантика отдельных битов `draw_flags`, `prepass_flags`, `instance_flags` и `flare::flags` за пределами того, что видно по условиям в коде.
