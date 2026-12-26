# Hyperlib core

## Назначение

`src/hyperlib` содержит базовые утилиты реконструированного движка Hyperlinked: контейнеры без владения, обёртки над памятью, математику, хеширование, хуки, аппаратные точки останова и доступ к глобальным переменным оригинального исполняемого файла. Заголовки `src/hyperlib/collections` добавляют реализации контейнеров в стиле EASTL и строку на их основе.

Модуль задуман как фундамент, на который опираются остальные подсистемы: почти все заголовки подключаются через [shared.hpp](../src/hyperlib/shared.hpp). Часть файлов — только объявления или пустые единицы трансляции, а часть — перенос адресов и структур из оригинального бинарника.

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
| --- | --- | --- |
| [array.hpp](../src/hyperlib/array.hpp) | Обёртки-представления над внешней памятью | `span<T>`, `read_only_span<T>`, `array<T, Length>` |
| [bench.cpp](../src/hyperlib/bench.cpp) | Реализация замеров времени | `bench::get_free_bench_id`, `get_current_average`, `get_total_average`, `print`, `reset` |
| [bench.hpp](../src/hyperlib/bench.hpp) | Замеры времени и макрос | `bench`, `bench::mark`, `sort_type`, `BENCHMARK()` |
| [bitset.hpp](../src/hyperlib/bitset.hpp) | Битовые наборы | `bitset<Size>`, `bit_table` |
| [chunk.hpp](../src/hyperlib/chunk.hpp) | Идентификаторы блоков данных и заголовок чанка | `block_id`, `chunk` |
| [dbgbreak.cpp](../src/hyperlib/dbgbreak.cpp) | Аппаратные точки останова через регистры отладки | `dbgbreak::set`, `dbgbreak::remove`, `detail::update_thread_context` |
| [dbgbreak.hpp](../src/hyperlib/dbgbreak.hpp) | Интерфейс точек останова | `dbgbreak`, `result`, `when`, `breakpoint` |
| [function.hpp](../src/hyperlib/function.hpp) | Псевдонимы типов указателей на функции | `action`, `action1..4`, `function`, `function1..4` |
| [global_vars.hpp](../src/hyperlib/global_vars.hpp) | Глобальные переменные по адресам оригинала | `global::should_exit_game`, `frame_counter`, `world_time_frames` и др. |
| [hashing.hpp](../src/hyperlib/hashing.hpp) | Хеши имён | `hashing::bin`, `hashing::vlt`, `bin_const`, `vlt_const` |
| [hook.hpp](../src/hyperlib/hook.hpp) | Запись инструкций и патчи по адресам | `hook::set`, `jump`, `call`, `return_value`, `nop`, `retn`, `write`, `write_string` |
| [linked_list.hpp](../src/hyperlib/linked_list.hpp) | Внедряемый двусвязный список | `linked_node<T>`, `linked_list<T>` |
| [math.cpp](../src/hyperlib/math.cpp) | Реализация математики и таблиц | `math::sin/cos/tan/cot`, `arc_sin`, `arc_tan`, матричные операции |
| [math.hpp](../src/hyperlib/math.hpp) | Векторы, матрицы, границы, настройки пространства | `vector2/3/4`, `matrix4x4`, `bounds`, `space_settings`, `math` |
| [options.hpp](../src/hyperlib/options.hpp) | Настройки по адресам оригинала | `options::texture_filtering`, `vsync_on`, `screenshot_directory` и др. |
| [platform.hpp](../src/hyperlib/platform.hpp) | Определение платформы и разрядности | `PLATFORM_*`, `PROCESSOR_*`, `TARGET_64BIT`, `CACHE_LINE_SIZE` |
| [random.hpp](../src/hyperlib/random.hpp) | Генератор случайных чисел | `random::get`, `random::engine_`, `random::seed_` |
| [shared.hpp](../src/hyperlib/shared.hpp) | Общие включения и макросы | `ASSERT_SIZE`, `ASSERT`, `HYPER_FAIL`, `hyper_interface`, `CREATE_ENUM_*_OPERATORS` |
| [string.cpp](../src/hyperlib/string.cpp) | Единица трансляции строк | Только `#include <hyperlib/string.hpp>` |
| [string.hpp](../src/hyperlib/string.hpp) | Форматирование и разбор строк | `string::format`, `string::length`, `copy_s`, `to_uint` |
| [time.hpp](../src/hyperlib/time.hpp) | Время и таймер | `time`, `time::point_type`, `timer` |
| [bplist.cpp](../src/hyperlib/collections/bplist.cpp) | Пустая единица трансляции | Нет содержимого |
| [bplist.hpp](../src/hyperlib/collections/bplist.hpp) | Список узлов-объектов | `bpnode<T>`, `bplist<T>` |
| [bstl.cpp](../src/hyperlib/collections/bstl.cpp) | Аллокатор на `fast_mem` | `bstl::allocator::allocate`, `deallocate` |
| [bstl.hpp](../src/hyperlib/collections/bstl.hpp) | Базовый аллокатор | `bstl::allocator_base`, `bstl::allocator` |
| [eastl.cpp](../src/hyperlib/collections/eastl.cpp) | Красно-чёрное дерево, операции над узлами | `rbtree_increment`, `rbtree_insert`, `rbtree_erase`, повороты |
| [eastl.hpp](../src/hyperlib/collections/eastl.hpp) | Контейнеры в стиле EASTL | `vector`, `rbtree`, `set`, `map`, `rbtree_node_base` |
| [string.cpp](../src/hyperlib/collections/string.cpp) | Реализация `vector_string` | `vector_string::vector_string`, `length`, `empty` |
| [string.hpp](../src/hyperlib/collections/string.hpp) | Строка поверх `eastl::vector<char>` | `vector_string` |

## Контракты и инварианты

### Представления памяти без владения

`span<T>`, `read_only_span<T>` и `array<T, Length>` из [array.hpp](../src/hyperlib/array.hpp) хранят только указатель и длину (у `array` — один указатель, длина задаётся параметром шаблона). Они не выделяют и не освобождают память; время жизни буфера задаёт вызывающий. Конструкторы принимают `T*`, `intptr_t`, `uintptr_t` или C-массив, что позволяет накладывать типы на произвольные адреса. `operator[]` проверяет границы через `assert` только в отладочной сборке; в релизе проверок нет.

`chunk` из [chunk.hpp](../src/hyperlib/chunk.hpp) — тоже представление: заголовок из двух `std::uint32_t` (`id_`, `size_`), а `data()` вычисляется как `this + 1`, то есть полезная нагрузка лежит сразу за заголовком. `end()` равен `data() + size_`. `is_container()` проверяет старший бит идентификатора (`0x80000000`). Значения `block_id` — это перенесённые константы формата данных оригинала; их смысл известен только по именам.

### Раскладки и `ASSERT_SIZE`

Макрос `ASSERT_SIZE(T, N)` определён в [shared.hpp](../src/hyperlib/shared.hpp) как `static_assert(sizeof(T) == N, ...)`. Он используется, например, для `eastl::rbtree_node_base` в конце [eastl.hpp](../src/hyperlib/collections/eastl.hpp): размер зафиксирован как `0x10` (три указателя и цветовой байт с выравниванием). Структура `bench::mark` в [bench.hpp](../src/hyperlib/bench.hpp) объявлена с `__declspec(align(0x10))` и содержит массив из `0x20` длительностей, `total`, `max`, `count` и `id`; точный размер с учётом выравнивания в исходнике не зафиксирован и здесь не утверждается.

`space_settings` в [math.hpp](../src/hyperlib/math.hpp) хранит три оси, флаг `valid_`, три знака и байт `pad_`; конструктор проверяет, что оси попарно различны. `matrix4x4` состоит из 16 `float` и доступен и по полям, и через `operator[]`/`row`.

### Хеширование

[hashing.hpp](../src/hyperlib/hashing.hpp) задаёт два начальных значения: `initial_bin_hash = 0xFFFFFFFF` и `initial_vlt_hash = 0xABCDEF00`. `bin` реализует полиномиальный хеш с умножением на `0x21` (33) и добавлением символа. `vlt` реализует вариацию хеша Дженкинса (lookup2) с константой `0x9E3779B9`. Для `nullptr` или пустой строки возвращается `0` (или переданный префикс в перегрузке с префиксом). Это чистые `constexpr`-функции.

### Список

[linked_list.hpp](../src/hyperlib/linked_list.hpp) реализует внедряемый (intrusive) циклический двусвязный список: `linked_node<T>` содержит `next_` и `prev_`, а `linked_list<T>` — один узел-заголовок `head_`. Элементы не копируются и не выделяются списком; он лишь связывает уже существующие объекты, наследующие `linked_node`. `empty()` проверяет, что `head_.next_ == &head_`. `bplist` и `bpnode` в [bplist.hpp](../src/hyperlib/collections/bplist.hpp) надстраивают это: `bpnode<T>` добавляет указатель `T* object`, а `bplist<T>` наследует `linked_list<bpnode<T>>`.

### Контейнеры EASTL

[eastl.hpp](../src/hyperlib/collections/eastl.hpp) содержит собственные реализации `vector`, красно-чёрного дерева `rbtree` и построенных на нём `set` и `map`. `vector` владеет буфером через `Allocator` (по умолчанию `bstl::allocator`) и поддерживает тройку `begin_`/`end_`/`capacity_`. `rbtree` использует якорный узел `anchor_`, размер `size_` и аллокатор; `anchor_.parent` указывает на корень, `anchor_.left`/`right` — на минимум и максимум. Инварианты красно-чёрного дерева поддерживаются функциями `rbtree_insert`, `rbtree_erase` и поворотами из [eastl.cpp](../src/hyperlib/collections/eastl.cpp).

При росте `vector` вставляемое в конец значение конструируется в новом буфере до перемещения старых элементов, поэтому аргумент может ссылаться на элемент исходного вектора. Если конструктор или перемещение бросает исключение, этот путь освобождает новый буфер и уничтожает уже созданный последний элемент; часть старых элементов при неудачном перемещении может остаться в перемещённом состоянии. Вставка нескольких копий и `resize(size, value)` сохраняют копируемое значение до перемещения старых элементов. Диапазонное `erase` принимает конец диапазона `end()`, включая пустой диапазон `[end(), end())`. Эти проектные изменения проверены чтением кода; полная безопасность исключений других путей контейнера не установлена.

`set_capacity` сохраняет число элементов до освобождения прежнего буфера и не перераспределяет память при запросе текущей ёмкости. `shrink_to_fit` не перераспределяет её при равных размере и ёмкости; пустой вектор с резервом по-прежнему может его освободить. При исключении из `uninitialized_copy` или `uninitialized_move` в `realloc`, а также из `uninitialized_move` в `grow`, частично построенный диапазон уничтожается стандартным алгоритмом, а новый буфер освобождается; исходные элементы, уже перемещённые до исключения, не восстанавливаются. Другие пути контейнера могут иметь иные гарантии. Описания относятся к исходникам проекта, без подтверждения игрового поведения.

Конструктор копирования с явным аллокатором копирует элементы исходного вектора. Конструктор перемещения с явным аллокатором при равных аллокаторах передаёт буфер и сохраняет переданный аллокатор назначения; при разных — выделяет буфер назначения и перемещает элементы. При исключении частично созданный диапазон уничтожается стандартным алгоритмом, а буфер освобождается базовым объектом. Уже перемещённые исходные элементы могут остаться в изменённом состоянии; обработка нулевого результата аллокатора остаётся отдельным ограничением.

При замене аллокатора копирующим присваиванием `vector` сначала уничтожает элементы и освобождает прежний буфер его аллокатором. Перемещающее присваивание также освобождает прежний буфер, после чего передаёт буфер вместе с аллокатором. `swap` обменивает аллокаторы и буферы даже при неравных аллокаторах, без копирования элементов; указатели на элементы продолжают относиться к прежним элементам, теперь принадлежащим другому вектору. Это изменение проектной семантики относительно прежнего глубокого обмена при неравных аллокаторах. Обмен предполагает, что обмен аллокаторов не бросает исключений: иначе согласованность владения не гарантируется. Эти пути рассмотрены логически, без сборки и запуска.

`assign` выбирает категорию по итератору `initializer_list` и передаёт остаток однопроходного диапазона существующей перегрузке вставки. При одиночной вставке в конец `end_` меняется после успешного конструирования. В рассмотренных путях вставки при исключении уничтожаются завершённые новые участки и освобождается новый буфер; уже изменённые исходные значения не восстанавливаются. Нулевой результат аллокатора и переполнение расчётов ёмкости этими изменениями не обработаны, самовставка диапазона отдельно не подтверждена.

`vector_string` из [string.hpp](../src/hyperlib/collections/string.hpp) наследует `eastl::vector<char>` и добавляет пустое статическое хранилище `empty_array_`, используемое строками без собственного буфера. Деструктор в [string.cpp](../src/hyperlib/collections/string.cpp) при `begin_ == empty_array_` обнуляет указатели, чтобы базовый вектор не освободил статическую память; строка нулевой длины также может сохранять собственный буфер.

Копирующее и перемещающее присваивание различают статический пустой массив и собственный буфер по адресу, а не по длине строки. При замене хранилища они не освобождают общий массив и освобождают собственный буфер даже при нулевой длине. Копирование переиспользует достаточно большой собственный буфер либо получает новый; перемещение пустого собственного буфера восстанавливает нулевой символ, если в нём есть место. Другие унаследованные изменяющие операции `vector` отдельно не приспособлены к статическому массиву и инварианту завершающего нуля: например, `reserve`, `push_back` и `clear` требуют дополнительного исследования перед использованием как строковых операций.

При пересборке таблиц `effect::technique` копирует имя во временный узел и затем в таблицу назначения. Как и в `0x00725640`, конструктор копирования непустой строки переносит диапазон от начала до конца, включая внутренние нули, и дописывает терминатор. Запас после конца строки не копируется. Присваивание имеет отдельный путь.

Строка из EXE может ссылаться на общий пустой буфер `0x00A853A8`. Метод `uses_shared_empty_buffer` распознаёт оба адреса статической памяти. При присваивании и разрушении они исключаются из освобождения. Это существенно при очистке таблиц, созданных игрой до входа в детур.

### Аллокатор

[bstl.hpp](../src/hyperlib/collections/bstl.hpp) объявляет `bstl::allocator` с методами `allocate`/`deallocate`. В [bstl.cpp](../src/hyperlib/collections/bstl.cpp) оба варианта `allocate` игнорируют флаги и вызывают `fast_mem::instance.malloc(size, nullptr)`, а `deallocate` вызывает `fast_mem::instance.free(memory, size, nullptr)`. Операторы сравнения аллокаторов всегда считают их равными. Параметр `name_` хранится в `allocator_base`, но на поведение выделения не влияет.

Перегрузка с четырьмя аргументами также игнорирует `offset`: она не обеспечивает требуемое вызывающей стороной выравнивание. В рассмотренных вызовах местных `vector` и `rbtree` используется двухаргументная перегрузка; конкретного вызова четырёхаргументной в исходниках не найдено. Текущий [интерфейс upstream EASTL](https://github.com/electronicarts/EASTL/blob/master/include/EASTL/allocator.h) отдельно принимает выравнивание и смещение, но его реализация не является доказательством контракта реконструированной игры. Кроме того, нельзя просто перенаправить выровненное выделение в другой аллокатор: существующий `deallocate` всегда возвращает память в `fast_mem`, выбирая способ освобождения по размеру.

`vector_base::allocate` и создание узла дерева проверяют ненулевой результат через `ASSERT`; в production эта проверка отключена. Поэтому документированный возврат `nullptr` из `fast_mem` сам по себе не делает рост контейнеров устойчивым к нехватке памяти. Требования к поведению при отказе и безопасному прохождению исключений через игровые границы не установлены.

## Нативные адреса, мосты и что реконструировано

Ряд заголовков — это «мосты» к глобальным данным оригинального исполняемого файла. Они не содержат логики, а объявляют `static inline`-ссылки на абсолютные адреса:

- [global_vars.hpp](../src/hyperlib/global_vars.hpp): `should_exit_game` (`0x00A99560`), `frame_counter` (`0x00AB0A78`), `real_time_frames` (`0x00A62EE8`), `world_time_frames` (`0x00A62F04`), `world_time_elapsed` (`0x00A996F8`), `real_time_packed` (`0x00A99C60`), `world_time_packed` (`0x00A99C3C`), `allow_duplicate_solids` (`0x00A8FF90`), `duplicate_texture_warning_enabled` (`0x00A5E008`), `disable_fixup_tables` (`0x00A8FF94`), `dirty_solids` (`0x00A8FF98`), `dirty_textures` (`0x00A8FF9C`), `dirty_animations` (`0x00A8FFA0`), `fac_flush` (`0x00B69C58`).
- [options.hpp](../src/hyperlib/options.hpp): `texture_filtering` (`0x00A65384`), `allow_antialias` (`0x00A63D2C`), `antialias_level` (`0x00A6537C`), `vsync_on` (`0x00A65390`), `visual_treatment` (`0x00A65394`), `shader_detail` (`0x00A63E60`), `motion_blur_enabled` (`0x00A65360`), `world_detail` (`0x00A65370`), `shadow_detail` (`0x00A65398`), `rain_enabled` (`0x00A65380`), `sky_enabled` (`0x00A73358`), `particles_enabled` (`0x00A6536C`), `bone_animations_enabled` (`0x00A65354`), `road_reflection_detail` (`0x00A65358`), `envmap_textures_enabled` (`0x00A63E77`), `brightness` (`0x00B1EBA0`), `vehicle_reflection_rate` (`0x00A65340`), `max_vehicle_reflection_rate` (`0x00A653A8`), `rain_supported` (`0x00A653E8`), `motion_blur_supported` (`0x00A653C8`), `texture_filter_supported` (`0x00A653EC`), `bloom_effect_supported` (`0x00A653FC`), `texture_blend_supported` (`0x00AB0B00`), `bone_animations_supported` (`0x00A653BC`), `texture_animations_enabled` (`0x00A65368`), `flares_and_streaks_enabled` (`0x00A65364`), `nis_anim_scene_disabled` (`0x00AB0A9C`), `car_guys_camera` (`0x00A9E6C8`), `screenshot_directory` (массив `array<char, 260>` по `0x00AB0738`).
- [math.hpp](../src/hyperlib/math.hpp): при отсутствии `USE_HYPER_IDENTITY_MATRIX` единичная матрица `matrix4x4::identity_` ссылается на `0x00B1DEF0`; при определённом макросе она создаётся в [math.cpp](../src/hyperlib/math.cpp) как статическое значение.

Эти адреса относятся к 32-битному адресному пространству оригинала; соответствие конкретных структур и их типов реконструировано по использованию, и точная семантика каждого поля в исходнике не документирована. [hook.hpp](../src/hyperlib/hook.hpp) — общий мост для записи в произвольные адреса: он умеет ставить `jmp`/`call` (относительное смещение `target - address - 5`), писать `mov`+`retn`, заполнять `nop`, писать байты и строки. Это инструмент патча, а не безопасная абстракция: адреса и размеры не проверяются.

[dbgbreak.cpp](../src/hyperlib/dbgbreak.cpp) на Windows работает с регистрами `Dr0`–`Dr3` и `Dr7` текущего потока через `GetThreadContext`/`SetThreadContext`, размечая локальные точки останова на чтение/запись/исполнение и размер 1/2/4/8 байта. На других платформах `set` возвращает `unsupported_platform`, а `remove` пуст.

`platform.hpp` реконструирует макросы платформ и процессоров оригинала (`PLATFORM_WINDOWS`, `PLATFORM_PS4`, `PLATFORM_XBOXONE`, `PLATFORM_LRB`, `PROCESSOR_X86_64` и др.), а также `TARGET_64BIT`, `MISALIGNED_SUPPORT_LEVEL` и `CACHE_LINE_SIZE`. `PRODUCT_NAME` задан как `"Hyperlinked"`.

## Владение, время жизни и потоки

- `span`, `read_only_span`, `array`, `chunk` не владеют памятью и не продлевают время жизни буфера.
- `linked_list`/`bplist` не владеют узлами: удаление из списка не освобождает объект.
- `eastl::vector`, `eastl::rbtree`, `eastl::set`/`map` владеют элементами и освобождают их через аллокатор при разрушении; `bstl::allocator` перенаправляет выделение в `fast_mem`.
- `bench` хранит глобальные статические `marks_` и `names_`; объект `bench` лишь измеряет интервал между конструктором и деструктором и накапливает результат.
- `vector_string` не владеет общими буферами `empty_array_` и `0x00A853A8`.
- Синхронизации нет ни в одном из этих файлов: статические буферы (`string::buffer_`, `random::engine_`, `bench::marks_`) и глобальные ссылки не защищены и не потокобезопасны. `dbgbreak` намеренно работает только с контекстом текущего потока.

## Нерешённое

- Точная семантика и размеры структур, стоящих за адресами в [global_vars.hpp](../src/hyperlib/global_vars.hpp) и [options.hpp](../src/hyperlib/options.hpp), не установлены; известны только типы ссылок и имена.
- Полный набор значений `block_id` и их соответствие форматам файлов не документирован; значения взяты как есть.
- Точный размер и раскладка `bench::mark` с учётом `align(0x10)` в исходнике не зафиксированы.
- [bplist.cpp](../src/hyperlib/collections/bplist.cpp) пуст (0 строк); назначение пустой единицы трансляции — неизвестно.
- [string.cpp](../src/hyperlib/string.cpp) содержит только включение заголовка; какая часть `string` должна была иметь отдельную реализацию — неизвестно.
- Реальное поведение `eastl`-контейнеров на граничных случаях (например, `set_capacity`, `shrink_to_fit`, hinted-вставки) не проверялось сборкой или тестами; часть путей содержит `ASSERT`, который в релизе исчезает.
- Соответствие `fast_mem` и оригинального менеджера памяти не рассматривается в этом файле.
