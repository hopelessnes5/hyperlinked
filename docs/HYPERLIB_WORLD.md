# hyperlib: world, cars, vault

## Назначение

Этот документ описывает 12 файлов из трёх подсистем `hyperlib`: `world` (коллизии, сетка мира, физика, инициализация мира), `cars` (загрузчик автомобилей) и `vault` (система атрибутов/данных). Материал собран только по исходникам: структуры и константы взяты из заголовков, а поведение — из определений функций. Там, где источник не даёт ответа, явно указано **unknown**.

Общая модель проекта: заголовки восстанавливают структуры оригинального исполняемого файла (`ASSERT_SIZE` фиксирует размеры), а `.cpp`-функции либо реализуют логику заново, либо переадресуют вызов в оригинальный код по адресу через `call_function`/`reinterpret_cast`. Пустые `.cpp` означают, что соответствующая логика ещё не восстановлена.

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
| --- | --- | --- |
| [collision.hpp](../src/hyperlib/world/collision.hpp) | Структуры коллизийного мира: перечисления, треугольники, инстансы, объекты, триггеры, упаковки секций и реестр ассетов. | `collision`, `collision::manager`, `collision::triangle`, `collision::collider`, `collision::instance`, `collision::object`, `collision::trigger`, `collision::pack`, `collision::assets` |
| [collision.cpp](../src/hyperlib/world/collision.cpp) | Самостоятельное тело `manager::get_world_height_at_point_rigorous` (`0x00816DF0`) и конструктор/деструктор `assets` (аллокация карт, массива упаковок, хуки). | `collision::manager::get_world_height_at_point_rigorous`, `collision::assets::assets`, `collision::assets::~assets`, `collision::assets::ctor`, `collision::assets::dtor` |
| [grid.hpp](../src/hyperlib/world/grid.hpp) | Пространственная сетка мира: узлы, острова, менеджер сетки и построитель `maker`. | `grid`, `grid::elem_type`, `grid::node`, `grid::island`, `grid::manager`, `grid::maker` |
| [grid.cpp](../src/hyperlib/world/grid.cpp) | Заготовка для `grid::maker::set_start_position`. | `grid::maker::set_start_position` |
| [physics.hpp](../src/hyperlib/world/physics.hpp) | Пустой каркас класса физики. | `physics` |
| [physics.cpp](../src/hyperlib/world/physics.cpp) | Пустой файл (0 строк), реализации нет. | — |
| [world.hpp](../src/hyperlib/world/world.hpp) | Интерфейс управления миром: инициализация, зоны видимости, небо, scenery-группы, топология. | `world`, `world::init`, `world::init_visible_zones`, `world::notify_sky_loader`, `world::enable_barrier_scenery_group`, `world::disable_all_scenery_groups`, `world::init_topology_and_scenery_groups`, `world::redo_topology_and_scenery_groups` |
| [world.cpp](../src/hyperlib/world/world.cpp) | Реализация методов `world`, часть через оригинальные адреса, часть через другие подсистемы. | те же методы плюс `world::permanent_scenery_groups` |
| [car_loader.hpp](../src/hyperlib/cars/car_loader.hpp) | Структура состояния загрузчика автомобилей (режимы, флаги, списки загруженных пакетов, пул памяти). | `car_loader` |
| [car_loader.cpp](../src/hyperlib/cars/car_loader.cpp) | Пустой файл (0 строк), реализации нет. | — |
| [attrib.hpp](../src/hyperlib/vault/attrib.hpp) | Система атрибутов: интерфейсы, описание типов, хранилище `vault`, коллекции, классы, инстансы, база данных и набор `gen`-структур. | `attrib`, `attrib::definition`, `attrib::vault`, `attrib::collection`, `attrib::cls`, `attrib::instance`, `attrib::database`, `attrib::gen` |
| [attrib.cpp](../src/hyperlib/vault/attrib.cpp) | Ссылки на коллекции и очередь базы. Вызов оригинала в `node::get` и поиск через `collection::find`. | `attrib::instance`, `enqueue_collection`, `attrib::node::get`, `attrib::cls::collection` |

## Контракты и инварианты

### Размеры и раскладка (`ASSERT_SIZE`)

`collision.hpp` фиксирует размеры: `surface` `0x02`, `manager` `0x08`, `triangle` `0x30`, `world_pos` `0x3C`, `collider` `0x98`, `article` `0x10`, `strip_sphere` `0x10`, `vertex` `0x08`, `edge` `0x20`, `instance` `0x40`, `managed_instance` `0x08`, `managed_instance_map` `0x1C`, `object` `0x70`, `object_map` `0x1C`, `trigger` `0x40`, `trigger_set` `0x1C`, `pack` `0x18`, `assets` `0x58`.

`grid.hpp` фиксирует: `node_elem` `0x08`, `node_elem_list` `0x10`, `callback_func_list` `0x10`, `node` `0x14`, `island` `0x0A`, `manager` `0x28`, `maker` `0x64`.

`attrib.hpp` фиксирует: `i_type_handler` `0x04`, `i_allocator` `0x04`, `i_garbage_collector` `0x04`, `type_table` `0x1C`, `string_key` `0x08`, `type_desc` `0x14`, `definition` `0x10`, `vault` `0x58`, `array` `0x08`, `node` `0x0C`, `key_map` `0x0C`, `collection_key_map::node` `0x0C`, `collection_key_map` `0x0C`, `cls` `0x08`, `cls_private` `0x30`, `collection` `0x20`, `ref_spec` `0x0C`, `attribute` `0x10`, `instance` `0x10`, `database` `0x08`, `class_table::node` `0x0C`, `class_table` `0x0C`, а также `gen`-типы: `emitterdata` `0x10`, `particle_animation_info` `0x08`, `particle_texture_record` `0x08`, `emitterdata::layout` `0x124`, `lightstreak` `0x10`, `spline_record` `0x08`, `lightstreak::layout` `0x24`, `timeofdaylighting` `0x10`, `timeofdaylighting::layout` `0x64`, `visuallook` `0x10`, `visuallook::layout` `0x104`, `visuallookeffect` `0x10`, `visuallookeffect::layout` `0x50`.

`car_loader.hpp` не содержит `ASSERT_SIZE`; его размер и выравнивание не зафиксированы источником.

### Форматы и кодировки

- `collision::vertex::position()` умножает `int16` координаты на `0.0078125f` (1/128). `collision::strip_sphere::true_radius()` умножает `radius` на `0.0625f` (1/16), то есть радиус хранится в 1/16 единицы.
- `collision::pack` хранит `section_number`, счётчики и указатели на массивы `instances`/`objects` плюс `uheader* header`.
- `attrib::definition` содержит `offset`, `size`, `max_count`, `flags` и `alignment`; флаги `e_flags` задают `is_array`, `is_in_layout`, `is_bound`, `is_not_searchable`, `is_static`.
- `attrib::vault` содержит счётчики ссылок (`reference_count`), зависимости (`dependencies`, `dependency_data_block`, `dependency_ids`), экспорты (`exports`, `export_data`, `export_ids`) и счётчики `dependencies_count`, `resolved_count`, `exports_count`, `allocated_exports_count`, `loaded_exports_count`. Точная семантика полей `data_01_04` и `data_02_04` — **unknown**.
- `collision::pack::packs` и `collision::pack::pack_count` статичны; `collision::assets::instance` также статичен.

### Владение

- `collision::assets` владеет двумя хеш-картами (`managed_instance_map`, `object_map`) и массивом `pack::packs`. Конструктор выделяет их через `memory::malloc` (в `_DEBUG` — `malloc_debug`) и размещает объекты `new`; деструктор освобождает их.
- В `~assets` значения `managed_objects` освобождаются через импорт `free` по адресу `0x009C1258` (собственное тело `0x006A1590`: `JMP dword ptr [0x009C1258]`, `ev_153602ba...`), после чего вызываются деструкторы карт и освобождается память.
- Каждая запись `pack` освобождается через `fast_mem::instance.free(current, sizeof(pack), nullptr)`; перед этим обнуляются `attached_article` у инстансов и счётчики/указатели упаковки.
- `attrib::instance` учитывает ссылку в 16-битном `collection->table.reference_count` по смещению `+8`. Отдельный счётчик `attrib::vault` в этом пути не используется.

## Нативные адреса и мосты

Перечисленное ниже — точки перехода к оригинальному бинарнику; восстановленное поведение вокруг них реализовано в исходниках.

`collision.cpp`:
- `0x00816DF0` — `collision::manager::get_world_height_at_point_rigorous`: самостоятельное тело с внешними нативными callee `0x00816D30` (быстрый запрос), `0x00404A20` (инициализация 0x58-байтного результата) и `0x00814D70` (SEH-raycast fallback); контракты и оговорки — в [очереди](RECONSTRUCTION_QUEUE.md).
- `0x00812879`, `0x00812B89` (`WCollisionMgr::GetInstanceListGuts`), `0x00812E69` (`WCollisionMgr::GetObjectListGuts`) — адреса, куда через `hook::set<std::uint16_t>` записывается `pack::pack_count` (в конструкторе) и `0u` (в деструкторе).

`world.cpp`:
- `0x007BBE70` — `world::init` (`__cdecl`).
- `0x007AF8F0` — `world::notify_sky_loader` (`__cdecl`, `ev_6b626baf...`, `0x7AF8F0..0x7AF989`): собственное тело. При `[0x00A73358]==0` сразу выход; иначе `[0x00AB0414]` сравнивается беззнаково с `0xFFFF0300` (`CMP/JNC`): при `<` первый вызов `0x007AF7F0(0x00B77910, 0x00B76EC0, 0xBE43EDBB)`, второй `0x007AF7F0(0x00B76E58, 0x00B76EC0, 0xED85BA82)`, при `>=` константы меняются местами; затем `0x007AF7F0(0x00B77980, 0x00B76D60, 0x90F70174)`, запись `0xBF800000` (-1.0f) в `[0x00B76D88]` **до** `0x0044B400(0x00B76820, 0x00B76EC0)` и в `[0x00B76848]` **после**. Внешние `0x007AF7F0` и `0x0044B400` остаются нативными. Сборка, тесты и игра не проверялись.

`grid.hpp`: статический `maker::instance` размещён по `0x00B77EB8`.

`collision.hpp`: `pack::packs` по `0x00B77EB0`, `assets::instance` по `0x00B77EA0`.

`attrib.hpp`/`attrib.cpp`:
- `attrib::array::static_data` → `0x00462B60`.
- `attrib::node::get` → `0x00462BB0` (аргументы: `this`, `collection->layout`, `collection`).
- `attrib::cls` → `0x00463360` (`collection_count`), `0x004667D0` (`definition`), `0x00460620` (`definition_count`), `0x004652E0` (`first_collection`), `0x00465300` (`next_collection`), `0x00460630` (`first_definition`), `0x00466810` (`next_definition`).
- `attrib::collection::find` → `0x00465930`.
- `attrib::attribute::count` → `0x004640F0`.
- `attrib::instance` делегирует `attribute<T>` → `0x00463A80` и `get` → `0x00465700`. Конструктор из коллекции и деструктор реализованы в C++.
- `attrib::database`: `cls` → `0x004655E0`, `first_cls` → `0x00465630`, `next_cls` → `0x00465650`; `database::instance` по `0x00A8499C`.

Что восстановлено заново: обёртки и сигнатуры методов, структуры и их размеры, конструктор/деструктор `collision::assets`, логика включения scenery-групп в `world.cpp`, `attrib::cls::collection` (через `collection::find`). Что остаётся делегированием в оригинал: вычисление высоты мира, большинство методов `attrib`, доступ к данным массива и узлов.

## Владение, время жизни и потоки

- `collision::assets` создаётся/уничтожается явно через `ctor`/`dtor` (placement new и явный вызов деструктора). Глобальный указатель `assets::instance` указывает на текущий экземпляр.
- `pack::packs` живёт столько же, сколько `assets`: массив выделяется в конструкторе и освобождается в деструкторе вместе со всеми упаковками.
- Загружаемые упаковки (`pack`) освобождаются через `fast_mem`, а карты и их узлы — через `memory::malloc/free`; это две разные системы памяти, и смешивать их нельзя.
- В `00461340` ECX указывает на экземпляр, два аргумента стека задают коллекцию и порт (`ret 8`). Публичный конструктор передаёт порт 0. При пустой коллекции layout и flags остаются нулевыми. Иначе копируется layout из `+18h`, отсутствие source по `+1Ch` даёт flags = 1, счётчик увеличивается с разрядностью 16 бит. Повторный захват не удаляет запись из очереди.
- В `00469870` пустая коллекция даёт немедленный выход. При двух ссылках остаётся одна без обращения к базе. При одной или нуле записывается ноль и указатель передаётся в `00468CC0`. Пример потребителя — `007D541B` для поля автомобиля по `+3248h`. Оригинальный деструктор автомобиля пока выполняется в EXE.
- В `00468CC0` два аргумента снимает вызывающий код. В списке по `database::instance->privates + 44h` (байты) сравниваются адреса коллекций. Повтор оставляет порядок и размер без изменений. Новая запись занимает 12 байт в `fast_mem`, добавляется перед сторожевым узлом и увеличивает размер на один. При неудачном расширении пула в EXE после диагностики следует аварийная запись по нулевому адресу (0060BAA8–0060BAB7). Проектный fast_mem возвращает nullptr. C++ сообщает об отказе через PRINT_FATAL и оставляет список прежним. Коллекция с нулевым счётчиком в этом случае не поставлена в очередь. Дальнейшая обработка очереди и момент освобождения коллекции не подтверждены.
- `car_loader` хранит сырые указатели на загруженные списки и пул памяти; кто освобождает эти ресурсы, в исходнике не описано — **unknown**.
- Потоки: в исходниках нет мьютексов, атомиков или упоминаний потоков. Являются ли эти подсистемы однопоточными или вызываются из нескольких потоков, источник не устанавливает — **unknown**.

## Нерешённое

- `grid.cpp`: `set_start_position` пуст; реальная логика сетки, узлов и островов не восстановлена.
- `physics.hpp`/`physics.cpp`: класс пуст, реализация отсутствует; назначение физики в проекте — **unknown**.
- `car_loader.cpp` пуст; поведение загрузчика автомобилей известно только по полям структуры, включая недокументированное поле `wtf`.
- В `collision::collider`, `edge`, `instance`, `trigger` есть поля с неясной семантикой (`unknown` в `edge`, битовые поля `shape`/`type` в `trigger`); их точные значения и инварианты — **unknown**.
- `collision::surface` имеет только `char data[0x02]` и комментарий о наследовании от `carp surface`; связь с реальным `carp surface` не восстановлена.
- Полная семантика `attrib::vault` (версии, `user_id`, блоки `data_01_04`/`data_02_04`, зависимости и экспорты), схема владения коллекциями и инстансами, а также назначение `attrib::gen`-структур за пределами их раскладки — **unknown**.
- Не проверено на реальном бинарнике: соответствие всех `ASSERT_SIZE` фактической раскладке MSVC-структур и корректность вызовов `__thiscall`/`__cdecl` мостов. Сборки и тесты не выполнялись.
