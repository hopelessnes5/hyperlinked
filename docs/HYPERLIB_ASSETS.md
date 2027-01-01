# hyperlib/assets

## Назначение

Каталог `src/hyperlib/assets` содержит реконструкцию структур данных, перечислений и части функций оригинального исполняемого файла, отвечающих за ассеты: геометрию и модели, текстуры, эмиттеры и вспышк��, источники света, загрузчик чанков, сцену (scenery), пропы, триггеры, сплайны, PCA/UCAP-веса, `udata`/`ugroup` и анимации мира. Большинство заголовков описывают бинарные раскладки, проверяемые через `ASSERT_SIZE`; часть `.cpp`-файлов пуста и содержит только объявления, а часть реализует логику либо напрямую, либо через вызовы по абсолютным адресам (`call_function`).

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
| --- | --- | --- |
| [aabb.hpp](../src/hyperlib/assets/aabb.hpp) | Описание узла и дерева AABB | `aabb_node`, `aabb_tree`, `contains`, `query_leaf` |
| [aabb.cpp](../src/hyperlib/assets/aabb.cpp) | Реализация поиска листа по точке | `aabb_node::contains`, `aabb_tree::query_leaf_internal`, `aabb_tree::query_leaf` |
| [emitters.hpp](../src/hyperlib/assets/emitters.hpp) | Структуры системы эмиттеров/частиц | `emitter`, `flags`, `library`, `fx_trigger`, `particle`, `acid_particle_cloud`, `acid_effect`, `acid_emitter`, `system` |
| [emitters.cpp](../src/hyperlib/assets/emitters.cpp) | Пустой файл реализации | — |
| [flares.hpp](../src/hyperlib/assets/flares.hpp) | Структуры световых вспышек (flares) | `flare`, `type`, `flags`, `reflection`, `render`, `instance`, `pack`, `params` |
| [flares.cpp](../src/hyperlib/assets/flares.cpp) | Пустой файл реализации | — |
| [geometry.hpp](../src/hyperlib/assets/geometry.hpp) | Геометрия: материалы, меши, solid-объекты, модели, иерархия | `light_material`, `geometry`, `mesh_entry`, `platform_info`, `solid`, `list_header`, `model`, `hierarchy` |
| [geometry.cpp](../src/hyperlib/assets/geometry.cpp) | Реализация работы с моделями и поиска solid | `model::init/uninit/connect`, `apply_replacement_texture_table`, `platform_info::create_vertex_buffers`, `geometry::find_solid` |
| [lights.hpp](../src/hyperlib/assets/lights.hpp) | Описание источников света и их контекстов | `light`, `type`, `attenuation`, `shape`, `instance`, `pack`, `shaper`, `shaper_rigorous`, `dynamic`, `dynamic_pack`, `context` |
| [lights.cpp](../src/hyperlib/assets/lights.cpp) | Подготовка, обновление и отсоединение автомобильного света | `light::prepare_car_lights`, `light::update_car_light`, `light::update_car_lights`, `light::detach_car_lights` |
| [loader.hpp](../src/hyperlib/assets/loader.hpp) | Интерфейс загрузчика чанков и таблицы загрузки | `loader`, `streaming_entry`, `table`, статические методы загрузки |
| [loader.cpp](../src/hyperlib/assets/loader.cpp) | Обработка чанков, разбиение temp/perm, fixup таблиц | `service_resource_loading`, `load_chunks`, `verify_chunk_integrity`, `split_temp_perm_chunks`, `clobber_perm_chunks`, `load_temp_perm_chunks`, `post_load_fixup`, `fixup_tables_plat` |
| [pca.hpp](../src/hyperlib/assets/pca.hpp) | Описание PCA/UCAP-весов | `pca`, `channel_info`, `ucap_frame_weights`, `weights`, `blend_data`, `ucap_binder`, `blend_ucap` |
| [pca.cpp](../src/hyperlib/assets/pca.cpp) | Реализация смешивания UCAP-кадров | `pca::blend_ucap` |
| [props.hpp](../src/hyperlib/assets/props.hpp) | Спавнеры пропов и их паки | `props`, `spawner`, `spawner_pack`, `sync_overrides` |
| [props.cpp](../src/hyperlib/assets/props.cpp) | Перенаправление на нативную функцию | `props::sync_overrides` |
| [scenery.hpp](../src/hyperlib/assets/scenery.hpp) | Описание сцены: флаги, инфо, инстансы, группы, пакеты | `instance_flags`, `scenery`, `info`, `instance`, `tree_node`, `group`, `override_info`, `custom`, `section_box`, `pack` |
| [scenery.cpp](../src/hyperlib/assets/scenery.cpp) | Загрузка/выгрузка секций сцены, групп и иерархии | `group::enable/disable/find/loader/unloader`, `scenery::loader`, `loader_scenery_section`, `loader_override_infos`, `loader_model_hierarchy` |
| [spline.hpp](../src/hyperlib/assets/spline.hpp) | Описание быстрого сплайна | `quick_spline`, `basis_type`, `end_point_type` |
| [spline.cpp](../src/hyperlib/assets/spline.cpp) | Пустой файл реализации | — |
| [textures.hpp](../src/hyperlib/assets/textures.hpp) | Описание текстур, паков, анимаций и их статических таблиц | `texture`, `render_state`, `compression_type`, `info`, `pack`, `animation`, `page_range` |
| [textures.cpp](../src/hyperlib/assets/textures.cpp) | Инициализация render state, прокрутка, анимация текстур | `render_state::initialize`, `get_texture_info`, `get_texture_page_range`, `set_e_texture_key`, `get_scroll_s/t`, `get_scroll`, `update_animations` |
| [track.hpp](../src/hyperlib/assets/track.hpp) | Информация о солнце и треке | `sun_info`, `sun_texture`, `sun_alpha`, `layer`, `track_info` |
| [track.cpp](../src/hyperlib/assets/track.cpp) | Пустой файл реализации | — |
| [triggers.hpp](../src/hyperlib/assets/triggers.hpp) | Триггеры track-секций | `trigger`, `event_id`, `parameter_type`, `instance`, `pack` |
| [triggers.cpp](../src/hyperlib/assets/triggers.cpp) | Пустой файл реализации | — |
| [udata.hpp](../src/hyperlib/assets/udata.hpp) | Общие заголовки пользовательских данных | `ptr_offset`, `udata`, `ugroup`, `uheader` |
| [udata.cpp](../src/hyperlib/assets/udata.cpp) | Пустой файл реализации | — |
| [world_anims.hpp](../src/hyperlib/assets/world_anims.hpp) | Описание анимаций мира | `world_anim`, `rt_flags`, `rt_node`, `tree`, `library`, `instance`, `tree_pool`, `header` |
| [world_anims.cpp](../src/hyperlib/assets/world_anims.cpp) | Разбор чанков анимаций, слияние библиотечных анимаций | `find_library_tree`, `loader`, `unloader`, методы `instance` и `tree_pool` |

## Контракты и инварианты

### Размеры и раскладка (`ASSERT_SIZE`)

Все структуры проверяются статическими утверждениями размера. Зафиксированы:

- `aabb_node` = `0x30`, `aabb_tree` = `0x10`.
- `emitter::library` = `0x50`, `library::header` = `0x10`, `fx_trigger` = `0x30`, `effect_attrib_wrapper` = `0x10`, `emitter_attrib_wrapper` = `0x60`, `control` = `0x08`, `particle` = `0x40`, `acid_particle_cloud` = `0xD70`, `acid_effect` = `0xA0`, `acid_emitter` = `0x50`, `system` = `0xF0`.
- `flare::instance` = `0x30`, `flare::pack` = `0x60`, `flare::params` = `0x2C`.
- `light_material::instance` = `0xEC`; `geometry::texture_entry` = `0x08`, `light_material_entry` = `0x08`, `position_marker` = `0x50`, `smooth_vertex` = `0x08`, `smooth_vertex_info` = `0x0C`, `normal_smoother` = `0x0C`, `morph_target` = `0x0C`, `edge` = `0x0A`, `edge_list` = `0x08`, `selection_set` = `0x10`, `mesh_entry` = `0x90`, `platform_info` = `0x34`, `solid` = `0xE0`, `list_header` = `0x90`, `model` = `0x18`, `hierarchy` = `0x08 + sizeof(geometry::hierarchy::nodes)`, `hierarchy::map` = `0x1C`, `hierarchy::node` = `0x10`.
- `light::instance` = `0x60`, `pack` = `0x20`, `shaper` = `0x1C`, `shaper_rigorous` = `0xA0`, `dynamic` = `0x68`, `dynamic_pack` = `0x34`, `context::base` = `0x04`, `context::dynamic` = `0x1D0`, `context::particle` = `0x20`, `context::scenery` = `0x30`.

- `loader::streaming_entry` = `0x18`, `loader::table` = `0x2004`.
- `pca::channel_info` = `0x0C`, `ucap_frame_weights` = `0x8C`, `weights` = `0xB0`, `blend_data` = `0x14`.
- `props::spawner` = `0x40`, `spawner_pack` = `0x10 + sizeof(props::spawner)`.
- `scenery::info` = `0x48`, `instance` = `0x60`, `tree_node` = `0x30`, `override_info_hookup` = `0x04`, `preculler_info` = `0x80`, `group` = `0x14 + sizeof(group::overrides)`, `override_info` = `0x06`, `pack` = `0x44`.
- `quick_spline` = `0x2C`.
- `texture::render_state` = `sizeof(std::uint32_t)`; `page_range` = `0x20` (утверждение продублировано в заголовке дважды), `info` = `0x7C`, `index_entry` = `0x08`, `e_texture` = `0x10`, `pack_header` = `0x7C`, `vram_data_header` = `0x18`, `pack` = `0x28`, `animation` = `0x2C`, `animation::entry` = `0x0C`, `animation::plat` = `0x04`.
- `sun_info::layer` = `0x24`, `sun_info` = `0x110`.
- `trigger::instance` = `0x20`, `trigger::pack` = `0x20`.
- `udata` = `0x10`, `ugroup` = `0x10`, `uheader` = `0x10`.
- `world_anim::tree_info` = `0x04`, `end` = `0x04`, `rt_node` = `0x74`, `node` = `0x08`, `tree` = `0x44`, `header` = `0x10`, `tree_pool` = `0x504`.

В `geometry.cpp` дополнительно проверяется локальная `replacement_texture_registration` (`ASSERT_SIZE(..., 8)`), а `offsetof(count) == 4` и `offsetof(references) == 6` зафиксированы `static_assert`.

### Форматы данных

Проектный API `light::prepare_car_lights` регистрирует пакет, `update_car_light` обновляет одну запись, а `update_car_lights` обновляет фактический список записей пакета в порядке вставки, сопоставляя узлам матрицы по тому же индексу. Пакетное обновление сначала проверяет не более двух узлов и только затем пишет поля; пустой корректный список обрабатывается без изменений. Проверка связей между живыми узлами выполняется до записи, но не проверяет действительность произвольных указателей. Предусловия: пакет успешно подготовлен и остаётся живым, память записей стабильна, вызывающий код имеет исключительный доступ, список не содержит чужих узлов, массив матриц соответствует порядку списка. Обе функции обновления сохраняют `state` записи и `enabled` пакета. Это API не подключено к игровому пути.

- **AABB.** `aabb_node::contains` использует строгое неравенство: `|point - center| < extent` по каждой оси. Лист определяется как узел с `child_count < 0`; внутренний узел перебирает `children[10]` (индексы `int16`). В `query_leaf` под `USE_HYPER_AABB_NONRECURSIVE` используется явный стек на `0x100` элементов, иначе рекурсия от корня, причём при нулевом числе детей корень возвращается как лист.
- **Эмиттеры.** `flags` — битовая маска (`one_shot`, `delaying`, `start_delay_already_done`, `enabled`, `tracked_emitter`); `particle::variance` упакован в битовое поле (`pad:4`, `rotational_variance:8`, `color_variance:8`, `size_variance:8`, `rotation_axis:3`, `rotation_direction:1`). `library::header` объявлен с `align(0x04)` и при сумме видимых полей `4+4+4+2` имеет утверждённый размер `0x10`, то есть содержит 2 байта выравнивания/неизвестного хвоста.
- **Текстуры.** `render_state` — 32-битное битовое поле. 0x0073B9E0 начинает с существующего слова и сохраняет неустановленные биты. При blend_type=4 коэффициенты смешивания не меняются. Идентификаторы трёх классов многопроходного смешивания и класса alpha читаются из игровых глобальных переменных. Префикс SFX_TRACKBARRIER очищает запись альфы.
- **Чанки.** Формат чанков подразумевает заголовок `chunk` с `id()`, `size()`, `data()`, `end()`, `is_container()`, `aligned_data(alignment)`, `aligned_size(alignment)`. Глубина рекурсии в `verify_chunk_integrity` и `split_temp_perm_chunks` ограничена `10`, при превышении вызывается `HYPER_FAIL`. Выравнивание при разбиении temp/perm принудительно поднимается до `0x80` через `memory::overwrite_alignment`.
- **Триггеры.** `parameter_type` хранит уже вычисленные 32-битные хэши имён (`TREE`, `TUNNEL_ENTRY`, `INTERSECTION`, `PILLAR`, `FOUNTAIN`, `TRAFFIC_LIGHT`, `FREEWAY_SIGN`, `LAMPPOST`); `event_id` задаёт числовые идентификаторы событий.
- **`udata`/`ugroup`.** Битовые поля: у `udata` — `size:24`, `section:5`, `allocated:1`, `embedded:1`, `indexed:1`; у `ugroup` — `group_count:27`, `group_sorted:1`, `data_sorted:1`, `allocated:1`, `embedded:1`, `indexed:1`. `ptr_offset` — объединение `void* pointer` и `uint32 offset`.
- **PCA/UCAP.** `blend_ucap` берёт `channel_infos[type]`, вычисляет указатели на `vector_buffer`, `ranges`, `min_values` и два массива `short_weights` (для `curr_frame` и `next_frame`), затем для `weight_count` элементов пишет `min + lerp(curr, next, blend) * 0.000015259022f * range`. Константа соответствует `1/65535`.
- **Анимации мира.** `rt_node::bits` — объединение `frame_count:30`, `is_ping_pong:1`, `is_looping:1`; `tree` содержит до 8 узлов и 8 массивов кадров; `tree_pool` рассчитан на `0x100` инстансов с картой занятости.

### Владение

- Модели сцены создаются и уничтожаются через `geometry::model::pool` (`instance_pool<model>`); отсоединённые модели находятся в `model::unattached_list`.
- Паки сцены (`scenery::pack`) владеют span-массивами `infos`, `instances`, `tree_nodes`, `preculler_infos`, а также указателями `ngbbs` и `light_tex_list`, которые ссылаются на данные чанков.
- `acid_particle_cloud`, `acid_effect` и `acid_emitter` размещаются через собственные `instance_pool`; `acid_effect` имеет `ref_count` у облака и `delete_callback`.
- `loader::load_temp_perm_chunks` выделяет новый блок через `memory::malloc`/`malloc_debug`, освобождает исходный через `memory::free` и возвращает вызывающему новые `memory`/`size`.
- `world_anim::library_` выделяется вручную через `memory::malloc`/`malloc_debug` для `shared_solid_section` и освобождается в `unloader`; временное дерево `temp_tree_` статическое.

## Нативные адреса и мосты

В заголовках и реализациях сохраняются абсолютные адреса оригинального модуля. Это мосты к реконструкции; фактическая семантика по адресу часто неизвестна и помечена как unknown.

| Файл | Адрес | Что реконструируется/что известно |
| --- | --- | --- |
| [aabb.hpp](../src/hyperlib/assets/aabb.hpp), [aabb.cpp](../src/hyperlib/assets/aabb.cpp) | — | Адресов нет; логика реализована в исходнике. |
| [emitters.hpp](../src/hyperlib/assets/emitters.hpp) | `0x00B42EB8` | `instance_pool<acid_particle_cloud>*&` (пул облаков). |
| | `0x00B42EB4` | `instance_pool<acid_effect>*&`. |
| | `0x00B42EB0` | `instance_pool<acid_emitter>*&`. |
| | `0x00B4BE70` | `emitter::system& instance`. |
| [flares.hpp](../src/hyperlib/assets/flares.hpp) | — | Адресов нет. |
| [geometry.hpp](../src/hyperlib/assets/geometry.hpp) | `0x00A6B910` | `light_material::instance*& deafault` (имя с опечаткой в источнике). |
| | `0x00A6B980` | `float& spec_scale`; `0x009E8FBC` — `float& min_clamp`. |
| | `0x00A9017C` | `linked_list<list_header>&` (список загруженных solid-наборов). |
| | `0x00A8FF68` | `instance_pool<model>*&`; `0x00A901A0` — `linked_list<model>& unattached_list`. |
| | `0x00B70E5C` | `hierarchy::map& instance` (`eastl::map`). |
| | `0x00A8FFA8` | `float& total_find_time`; `0x00A901A8` — `loader::table& loaded_table`. |
| [geometry.cpp](../src/hyperlib/assets/geometry.cpp) | `0x00A8EC30` | Массив `replacement_texture_registration[182]`. |
| | `0x00A8FF6C` | `uint32& active_count` регистраций подмен текстур. |
| [lights.hpp](../src/hyperlib/assets/lights.hpp) | `0x00B479D4` | `linked_list<pack>& list`. |
| | `0x00A6C4A0`, `0x00A6CFE0` | `shaper_rigorous& world` и `& scenery`. |
| | `0x00B4CF20` | `linked_list<dynamic_pack>& list`. |
| [loader.hpp](../src/hyperlib/assets/loader.hpp) | `0x00A62B74` | `bool& split_vram_data`. |
| | `0x00A995F8` | `bool& post_load_fixup_disabled`. |
| | `0x00A995E8` | `size_t& chunk_movement_offset`. |
| [loader.cpp](../src/hyperlib/assets/loader.cpp) | `0x006B68D0` | `service_resource_loading` вызывает нативную функцию без аргументов. |
| | `0x006997A0` | `set_delayed_resource_callback(callback, param, std::uint8_t non_recursive)` — собственное тело (`ev_9170d2cb...`, `0x6997A0..0x6997F4`): при `non_recursive != 0` и байте `[0x00A995E0] != 0` (гейт читается только при ненулевом аргументе) пара `(callback, param)` пишется в таблицу по `0x00A992D8` со счётчиком `[0x00A995E4]`, иначе в таблицу `0x00A99358` со счётчиком `[0x00A995DC]`; шаг 8 байт, счётчик инкрементируется до записи, индекс доинкрементный, проверок границ нет. Владельцы таблиц и потребители не установлены. |
| | `0x00699320` | `call_chunk_loader(chunk*)` — собственное тело (`ev_a417565e...`, `0x699320..0x699371`): при `*chunk == 0` возврат 1; иначе `lookup = 0x0046D700(*chunk)`, при ненулевом вызов `[lookup+8](chunk)` и возврат его результата как есть; при нулевом `lookup` обход 23 указателей таблицы `[0x00A62B78, 0x00A62BD4)` с вызовом `(fn)(chunk)`, первый ненулевой нормализуется в 1, полный проход даёт 0. Объект lookup, слот +8, таблица и `0x0046D700` остаются нативными; их семантика не установлена. |
| | `0x006A83A0` | `unload_chunks(memory, size)` — нативный мост (статус `studied`, `ev_d6574cfe...`): `0x00732840`; при `end <= memory` сразу хвост; иначе сбор до 64 указателей чанков в кольцевой массив, reverse-обход с `0x0069A170([chunk])`, `0x0046CEC0()`, `0x0046D700(id)` → `[lookup+0xC](chunk)` или fallback `[0x00A62BD8..0x00A62C34)`; при нулевом результате `[lookup+0xC](chunk)` или при отказе всех fallback — запись по нулю `MOV [0],0` (ошибка оригинала); хвост при `[0x00A995F8]==0` вызывает `0x0046CEC0(); 0x00557F30()`. Внешний цикл `0x6A8457` при `count>64` не доказан, поэтому тело не перенесено. |
| [pca.hpp](../src/hyperlib/assets/pca.hpp) | `0x00AB0978` | `ucap_binder& ucap_bind` (указатель на функцию-биндер). |
| [props.hpp](../src/hyperlib/assets/props.hpp) | `0x00B785BC` | `linked_list<spawner_pack>& list`. |
| [props.cpp](../src/hyperlib/assets/props.cpp) | `0x0080D090` | `sync_overrides()` — нативный мост (статус `studied`, `ev_7016e531...`, `0x80D090..0x80D0BF`, `__cdecl void()` без проверок): один раз читает `[0x00B785BC]` в `EDX`, затем передаёт в `0x0080AC20` шесть аргументов: указатель на 5 неинициализированных стековых байт (`ESP3+0x0B`), значение `[0x00B785BC]`, трижды адрес `0x00B785BC` и ещё один неинициализированный dword (`[ESP3+0xC]`, перекрывающий байты 1..4 буфера); `ADD ESP,0x18`, `RET`. Ghidra-псевдокод пропускает 6-й аргумент (видит 5), но asm и `ADD ESP,0x18` однозначны. Перенос отложен: передача stack-garbage и семантика `0x0080AC20` не установлены. |
| [scenery.hpp](../src/hyperlib/assets/scenery.hpp) | `0x00A99630` | `bool& print_groups`. |
| | `0x00B71430` | `linked_list<group>& list`. |
| | `0x00A71C28` | `array<uint8, 0x1000u> enabled_table`. |
| | `0x00B69BE0` | `span<override_info>& table`. |
| | `0x00B70640` | `linked_list<pack>& list`. |
| | `0x00B69BC0`–`0x00B69BCC` | Четыре callback-указателя: model connection/disconnection, section connection/disconnection. |
| [scenery.cpp](../src/hyperlib/assets/scenery.cpp) | — | Реализовано в исходнике поверх структур; прямых `call_function` нет. |
| [spline.hpp](../src/hyperlib/assets/spline.hpp) | — | Адресов нет. |
| [textures.hpp](../src/hyperlib/assets/textures.hpp) | `0x00AB09C8` | `instance_pool<animation::plat>*& pool`. |
| | `0x00A9006C` | `linked_list<animation>& list`. |
| | `0x00AB09CC` | `uint32& mipmap_strip_count`. |
| | `0x00A8FFB0` | `info*& default_texture`. |
| | `0x00B43040`, `0x00B43038`, `0x00B4303C` | `headlights_texture`, `headlights_clip_texture`, `headlights_xenon_texture`. |
| | `0x00AB0A44`, `0x00AB0A48`, `0x00AB0A50`, `0x00AB0A4C` | `rvm_texture`, `rvm_mask_texture`, `pip_mask_texture`, `white_16x16_no_alpha_texture`. |
| | `0x00AB08C0` | `array<info*, 5u> ghost_car_textures`. |
| | `0x00AB09D0` | `array<IDirect3DCubeTexture9*, 5u> refl_cube_textures`. |
| | `0x00B42EA8` | `array<uint32, 2u> refl_cube_world_indices`. |
| | `0x00AB09E4` | `uint32& refl_cube_texture_count`. |
| | `0x00A921B0` | `loader::table& loaded_table`. |
| [textures.cpp](../src/hyperlib/assets/textures.cpp) | `0x0055CFD0` | `get_texture_info` — поиск на C++ по досье `ev_06fd329c...` (102 инструкции): кэш → обход пакетов (`0055CBF0` при `include_unloaded == 0`, прямой `00558360` без проверок данных при `!= 0`) → `00732860` → таблица `A8FA08/A8FAA8` → `default_texture`. Осознанное отличие: при пустой замене `nullptr` вместо записи по `0x00000000`. |
| | `0x0055A100` | `get_texture_page_range(key, bucket)`. Контракт по `ev_1c879828...`: `bucket > 0` — прямой поиск в bucket `[bucket*4+0x00A8FFC0]` на `count=[bucket*4+0x00A8FFD0]` (знаковый `JLE`), без проверки верхней границы `bucket`; `bucket <= 0` (`JLE`) — обход всех `[i*4+0x00A8FFC0]` для `i < [0x00A8FFBC]` (беззнаковый `JBE`, `TEST` после — сливает `==0`). Внутри — линейный поиск dword `key` по полю `+0x14` с шагом `0x20`, знаковый счётчик `JL`; при совпадении возвращается `base + i*0x20`, иначе возвращается значение `[0x00A8FFC0]` (не `nullptr`). Нативный мост сохранён: владельцы таблиц и допустимость default-указателя не установлены. |
| | `0x0055DF50` | `set_e_texture_key` — перепривязка на C++. |
| [track.hpp](../src/hyperlib/assets/track.hpp) | `0x00A8FFE4` | `span<sun_info>& instances`. |
| | `0x00A8FFEC` | `sun_info*& current`. |
| | `0x00A90190`, `0x00A6B950` | `sun_origin` и `sun_origin_normalized`. |
| [triggers.hpp](../src/hyperlib/assets/triggers.hpp) | — | Адресов нет. |
| [udata.hpp](../src/hyperlib/assets/udata.hpp) | — | Адресов нет. |
| [world_anims.hpp](../src/hyperlib/assets/world_anims.hpp) | `0x00A843F8` | `tree_pool& instance`. |
| | `0x00A9E6A4` | `bool& disable_animations`. |
| [world_anims.cpp](../src/hyperlib/assets/world_anims.cpp) | `0x00451040` | `instance::add_anim_node(tree&)` (`__thiscall`, `RET 0x4`). Контракт по `ev_3387b2b2...`: при знаковом `[tree] <= 0` (`TEST/JLE`) сразу выход; иначе для `i = 0..` пока `i < [tree]` (счётчик перечитывается каждую итерацию, `JL`) пишет два dword в `[this+0x14] + i*8`: `[tree+4+i*4]` (`nodes[i]`) по смещению `+0` и `[tree+0x24+i*4]` (`frames[i]`) по смещению `+4`. Нет проверок ёмкости, нулевого `[this+0x14]` и верхней границы 8 слотов; нативный мост сохранён до уточнения раскладки `instance`. |
| | `0x00459BF0` | `instance::init()` (`__thiscall`). |
| | `0x0045C740` | `tree_pool::alloc_tree(node_count)` (`__thiscall`, `RET 0x4`, SEH-пролог `0x995444`). Контракт по `ev_bd4217c2...`: `idx = 0x00450F00()`; при `idx == -1` возврат 0; иначе `ptr = 0x006A1560(0x2C)` и при ненулевом `ptr` вызывается конструктор `0x00459F40(node_count)` с `ECX = ptr`; результат (включая 0!) записывается в `instances[idx]` (`[this+idx*4]`); только при ненулевом результате `++instance_count` (`[this+0x500]`) и возврат `instances[idx]`, иначе возврат 0. `alloc_map` этим телом не трогается; нативный мост сохранён до разбора `0x00450F00`/`0x00459F40`/`0x006A1560`. |
| | `0x0045DC80` | `tree_pool::dealloc_tree(section_number)` (`__thiscall`, `RET 0x4`). Контракт по `ev_1a73273d...`: при `instance_count == 0` (`[this+0x500]`) сразу выход; иначе обход `i = 0..0xFF` с бюджетом `EBP = instance_count` (уменьшается только на ненулевых слотах; выход при `EBP == 0` на вершине цикла); для ненулевого `instances[i]` читается `word [ [ [instances[i]+0x14] ] + 0x62 ]` и сравнивается в 32 битах с аргументом в стеке (верхние 16 бит аргумента должны быть нулевыми для совпадения); при совпадении вызываются `0x0045C670` (`ECX=instances[i]`), `0x006A1590(instances[i])`, слот обнуляется, `instance_count--`; `break` после совпадения нет, `alloc_map` не трогается. Нативный мост сохранён до разбора `0x0045C670` и раскладки `instance`. |

### Поиск и привязка текстуры

Для ненулевого ключа попадание в `A8F208[key & 255]` проверяется по ключу самой текстуры. При совпадении функция сразу возвращает указатель, даже если данные выгружены. Флаг использования и порядок пакетов остаются прежними.

При промахе счётчик `A921B4[key & 0x1FFF]` разрешает обход списка `A90084`. В режиме загруженных текстур `0055CBF0` повторяет проверку для каждого пакета. Поиск `00558360` получает таблицу из заголовка `+74`, число записей (внутри трактуется как знаковое), смещение 0 и шаг 8. Без `include_unloaded` нужны данные `+50` и при ненулевом размере палитры ещё ненулевое поле `+54`. Назначение последнего по имени `weights` не установлено. Успех переносит пакет в начало, выставляет `used_flag` и обновляет обе таблицы кэша по ключу результата. В [textures.cpp](../src/hyperlib/assets/textures.cpp) обе ветви используют `find_indexed_texture`. При `include_unloaded == false` метод `find_loaded_texture` воспроизводит дополнительные проверки `0055CBF0` на C++. Внешним остаётся поиск индекса `00558360`.

Далее идут `00732860` и первая совпавшая запись `A8FA08/A8FAA8`, даже если её указатель пуст. Нулевой ключ пропускает весь поиск. При запросе замены нужна установленная `default_texture`. Если она пуста, C++ возвращает `nullptr`, тогда как `0055D0F3` пишет по нулевому адресу. Потребители, сразу разыменовывающие результат, по-прежнему требуют инициализации.

У промаха три разных потребителя. `0055DF50` запрашивает `(key, false, false)` и может поставить узел в очередь. `0055D270` ищет обе записи с `(key, false, true)` и при отсутствии любой возвращает 0. `00748100` запрашивает `(key, true, false)` и сохраняет результат по `this+4C`. Только последний из трёх путей запрашивает замену. В C++ загрузка некоторых эффектов сразу читает `pinfo->texture`, поэтому пустая замена по-прежнему представляет риск.

При равном ключе `0055DF50` ничего не меняет. При смене снимает старую связь только для ненулевого старого ключа. Новый ноль очищает указатель. Иначе поиск без замены и без выгруженных данных определяет, куда добавить узел в хвост — в список пакета `+20` либо в очередь `A941FC`. Загрузчик `0055DFC0` переносит совпавшие узлы из очереди в пакет.

## Владение, время жизни и потоки

- **Модели.** `geometry::model` связана с `solid` через `model_list`; `connect` сначала отсоединяет от текущего solid, `uninit` освобождает таблицу подмен текстур через счётчик ссылок в регистрациях. `model::init` при ненайденном solid добавляет модель в `unattached_list`.
- **Снятие привязок.** В `0055BF70` модель передаётся через ECX, стековых аргументов нет. `model::release_bindings` связывает соседей при ненулевом ключе или наличии solid. При нулевом ключе и пустом solid список не затрагивается. Собственные ссылки узла остаются прежними. Для корректного списка это совпадает с EXE, а при отсутствующем соседе проектный `disconnect` пропускает запись через него. Затем обнуляются solid и ключ. Ненулевая таблица подмен передаётся в `005587D0` один раз. Указатель и 16-битный счётчик модели очищаются даже при отсутствии регистрации.
- **Граница владения.** При исходном LOD 2 вызов `release_bindings` оставит 2 в поле `+16h`, тогда как проектный `uninit` дополнительно запишет −1. В [frontend_entry::destroy](../src/hyperlib/renderer/vehicle_render_conn.cpp) при отсутствии модели по `+E50` пропускаются оба шага. При её наличии после снятия привязок владелец возвращает слот в пул `00A8FF68` через `0046F420` и очищает свой указатель. Повторное чтение модели после возврата слота недопустимо.
- **Счётчик ссылок подмен текстур.** `release_replacement_textures` уменьшает `references`; при нуле запись обнуляется и уменьшается `active_count`. Массив регистраций фиксированного размера `182`.
- **Сцена.** `scenery::pack` добавляется в `pack::list` (для `shared_scenery_section` — в начало через `add_before`), при выгрузке удаляется. `group::enabled_table` очищается при выгрузке групп, после чего `enabled_table[0] = 1u`. `override_info::table` — span, очищаемый при выгрузке.
- **Загрузчик.** `load_temp_perm_chunks` меняет владельца буфера: исходный блок освобождается, вызывающий получает новый. `post_load_fixup` сбрасывает глобальные флаги `dirty_solids`, `dirty_textures`, `dirty_animations` после исправления таблиц.
- **Анимации мира.** `library_` выделяется один раз для `shared_solid_section` и освобождается при выгрузке; для остальных секций используется `tree_pool::dealloc_tree`. Пул рассчитан на `0x100` инстансов.
- **Потоки.** В исходниках нет примитивов синхронизации, мьютексов или атомарных операций; сведения о потокобезопасности этих структур отсутствуют (unknown). `BENCHMARK()` присутствует в `aabb_tree::query_leaf` и `texture::update_animations`, но его реализация находится вне этого каталога.

## Нерешённое

- Точная семантика многих полей неизвестна и помечена в источнике как unknown: `particle::force_field_data`, `acid_particle_cloud::unknown`, `acid_effect::unk`, `unk0`, `unk1`, `unk_float`, `system::unknown_0`, `data_18`, `data_14`, `mesh_entry::unknown_4`–`unknown_8`, `idk_yet`, `context::dynamic::idk_vector4`, `weights::average`, `texture::info::unknown`, `rt_node::unknown0x6E`.
- `geometry::mesh_entry::chunk_data` помечен `#TODO`; тип и формат данных чанка не установлены.
- `track_info` объявлен с `// #TODO` и не содержит полей.
- `geometry::hierarchy` имеет утверждение `ASSERT_SIZE(geometry::hierarchy, 0x08 + sizeof(geometry::hierarchy::nodes))`; `nodes` — массив `node[1]`, поэтому точная интерпретация выражения зависит от контекста `sizeof` и остаётся неизвестной.
- Порядок отдельных записей битов в `texture::render_state::initialize` требует дальнейшей сверки со скомпилированным кодом.
- `flare::reflection` (`none`, `topo`, `fast`) и `flare::render` (`norm`, `env`, `refl`, `cat_p1`, `cat_p2`) описаны перечислениями, но их влияние на рендер в этом каталоге не реализовано.
- Часть функций представлена только объявлениями: `texture` (кроме перечисленных в `textures.cpp`), `light_material`, `geometry::hierarchy` и другие; их тела находятся в нативном модуле и не реконструированы здесь.
- В шести `.cpp` нет реализации (`emitters`, `flares`, `spline`, `track`, `triggers`, `udata`). Описание типов находится в соответствующих заголовках.
- Потокобезопасность и межпоточное владение указателями `instance_pool`, `linked_list` и span-массивами не документированы в исходниках (unknown).
