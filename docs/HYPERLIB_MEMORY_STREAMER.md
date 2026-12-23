# Память и стример Hyperlib

## Назначение

Документ описывает файлы `src/hyperlib/memory` и `src/hyperlib/streamer` проекта Hyperlinked: собственные аллокаторы, пулы и подсистему потоковой загрузки секций. Это описание по исходникам, а не публичный API. Все утверждения ниже взяты из кода; где поведение, конфигурация или соответствие конкретному исполняемому файлу не установлены, это помечено как неизвестное. Документ не подтверждает работу в игре, потокобезопасность или точные адреса в конкретной сборке `NFSC.exe`.

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
|---|---|---|
| [memory.hpp](../src/hyperlib/memory/memory.hpp) | Фасад кучи: типы пулов, упаковка параметров аллокации, шаблоны `allocate`/`destroy` | `memory`, `pool_type`, `memory_pool_info`, `create_allocation_params` |
| [memory.cpp](../src/hyperlib/memory/memory.cpp) | Реализация фасада и диспетчеризация аллокации по пулам | `memory::initialize`, `ware_malloc`, `largest_malloc`, `memory::free` |
| [memory_pool.hpp](../src/hyperlib/memory/memory_pool.hpp) | Базовый пул со списками свободных/занятых блоков и override-интерфейсом | `memory_pool`, `override_info`, `alloc_block`, `free_block`, `buffer_block` |
| [memory_pool.cpp](../src/hyperlib/memory/memory_pool.cpp) | Алгоритмы выделения и освобождения, слияние блоков, best fit, диагностика | `allocate_memory_internal`, `add_free_memory`, `release_memory`, `verify_pool_integrity_internal` |
| [fast_mem.hpp](../src/hyperlib/memory/fast_mem.hpp) | Быстрый аллокатор малых блоков со списками по `0x10` | `fast_mem`, `free_block`, `block_desc`, `alloc_desc` |
| [fast_mem.cpp](../src/hyperlib/memory/fast_mem.cpp) | Инициализация, расширение, раздача из списков, `core_alloc`/`core_free` | `malloc`, `free`, `create_block`, `split_or_expand` |
| [ea_allocator.hpp](../src/hyperlib/memory/ea_allocator.hpp) | Интерфейс внешнего аллокатора EA и теги запросов | `ea_allocator`, `tag_type`, `tag_value_pair`, `i_allocator` |
| [ea_allocator.cpp](../src/hyperlib/memory/ea_allocator.cpp) | Пустой файл; реализаций в исходниках нет | — |
| [frame_pool.hpp](../src/hyperlib/memory/frame_pool.hpp) | Линейный пул кадровых буферов | `frame_pool`, `frame_buffer`, `instance` |
| [frame_pool.cpp](../src/hyperlib/memory/frame_pool.cpp) | Реализация линейного пула и мосты к нативным буферным функциям | `init`, `malloc`, `reset`, `allocate_buffers`, `malloc_matrix` |
| [slot_pool.hpp](../src/hyperlib/memory/slot_pool.hpp) | Пул слотов с расширением цепочкой и менеджер пулов | `slot_pool`, `instance_pool<T>`, `slot_pool_manager`, `flags` |
| [slot_pool.cpp](../src/hyperlib/memory/slot_pool.cpp) | Цепочки слотов, расширение, `trim`, менеджер | `flush`, `malloc_array`, `expand`, `get_slot_number`, `get_allocated_slot` |
| [ts_memory_pool.hpp](../src/hyperlib/memory/ts_memory_pool.hpp) | Расширяемый пул стримера, подключаемый через `override_info` | `ts_memory_pool`, `heap_buffer`, `heap_header` |
| [ts_memory_pool.cpp](../src/hyperlib/memory/ts_memory_pool.cpp) | Куча с выравниванием `0x80` и дополнительными буферами | `allocate_memory`, `release_memory`, `get_override_info` |
| [streamer.hpp](../src/hyperlib/streamer/streamer.hpp) | Состояние стримера, секции, диски, позиции игроков | `streamer`, `section`, `disc_bundle`, `position_entry`, `loading_phase` |
| [streamer.cpp](../src/hyperlib/streamer/streamer.cpp) | Фазы загрузки и выгрузки, приоритеты, переключение зон | `handle_loading`, `allocate_section_memory`, `switch_zones`, `wait_for_current_loading_to_complete` |
| [sections.hpp](../src/hyperlib/streamer/sections.hpp) | Провайдер номеров секций и менеджер видимости | `game_provider`, `visible_section`, `boundary`, `drivable`, `manager` |
| [sections.cpp](../src/hyperlib/streamer/sections.cpp) | Разбор чанков видимости, границы, загрузки, `user_info` | `loader`, `find_closest_boundary`, `get_distance_outside` |
| [parameter_map.hpp](../src/hyperlib/streamer/parameter_map.hpp) | Карта параметров, слои и аксессоры | `parameter_map`, `accessor`, `layer`, `manager` |
| [parameter_map.cpp](../src/hyperlib/streamer/parameter_map.cpp) | Пустой файл; реализаций в исходниках нет | — |
| [track_path.hpp](../src/hyperlib/streamer/track_path.hpp) | Зоны и барьеры трассы | `track_path`, `zone`, `barrier`, `zone_info`, `manager` |
| [track_path.cpp](../src/hyperlib/streamer/track_path.cpp) | Реализация сброса барьеров и мосты к нативным функциям | `disable_all_barriers`, `enable_barriers`, `find_zone` |

## Контракты и инварианты

### Аллокаторы и заголовки блоков

`memory` в [memory.hpp](../src/hyperlib/memory/memory.hpp) задаёт `pool_type`: `main = 0x00`, `streamer = 0x07`, `online = 0x08`, `count = 0x10`. В 32-битной сборке `memory_alignment` равна `0x04`, при `TARGET_64BIT` — `0x08`.

Параметры аллокации упакованы в `std::uint32_t`:

- номер пула — младшие 4 бита (`params & 0x0F`);
- `start_from_top` — бит 6;
- `use_best_fit` — бит 7;
- выравнивание читается как `(params >> 6) & 0x1FFC`, записывается как `(alignment >> 2) << 8`;
- смещение читается как `(params >> 17) & 0x1FFC`, записывается как `(offset >> 2) << 19`.

`memory::create_allocation_params` собирает эти поля, а `overwrite_pool`, `overwrite_alignment` и `toggle_top_start` меняют отдельные части без пересборки целого. `memory::initialize_pool` по умолчанию задаёт `top_means_larger_address = false`, `overflow_pool_number = -1` и `default_alignment = 0x10`.

`memory_pool` в [memory_pool.hpp](../src/hyperlib/memory/memory_pool.hpp) хранит заголовок `alloc_block` непосредственно перед возвращаемым указателем. `allocation_magic`, `allocation_pool` и `allocation_size` читают его как `(alloc_block*)ptr - 1`. Магии: `free_magic = 0x44443333`, `alloc_magic = 0x22`, `alloc_override_magic = 0x69`; отладочные заполнители — `0xEEEEEEEE` для свободной памяти и `0xAAAAAAAA` для выделенной. `minimum_allocation()` равно `sizeof(alloc_block)`.

`memory::free` в [memory.cpp](../src/hyperlib/memory/memory.cpp) освобождает блок только при совпадении магии: обычная магия возвращает память в `memory_pool`, override-магия вызывает `override_info::release_memory`, иначе `HYPER_FAIL`. Двойное освобождение или чужой указатель не поддерживаются.

В текущем `ware_malloc` счётчик `total_allocations_` увеличивается после обычного вызова `pool.allocate_memory`, включая возврат `nullptr` после диагностики. Ветка `override_info` возвращает результат раньше и этот счётчик не меняет; `free` его не уменьшает. Следовательно, по одному имени счётчик нельзя считать ни числом успешных выделений, ни полным числом попыток. `get_allocation_count` возвращает это поле, а по адресу `0x00470FC0` установлен переход на его адаптер; нативный смысл и внешние обращения к полю пока не сопоставлены.

`memory_pool::allocate_memory_internal` выравнивает размер по `memory::memory_alignment` и поднимает минимум до `0x10`. Свободные блоки хранятся в списке, отсортированном по адресу, и при освобождении соседние блоки сливаются. Остаток после выделения допускается равным нулю или не меньше `0x10`. При `use_best_fit` выбирается блок с наименьшим остатком, иначе первый подходящий; направление обхода зависит от `start_from_top`. Если подходящего блока нет, пул выделяет через `::malloc` дополнительный буфер не меньше `100 KiB`, добавляет его как свободную память и повторяет попытку. Владение этим буфером остаётся у пула.

`fast_mem` в [fast_mem.hpp](../src/hyperlib/memory/fast_mem.hpp) держит `free_lists_[0x40]` с шагом `0x10`: размеры до `0x400` раздаются из списков, большие — через `core_alloc`. `core_alloc` использует `ea_allocator::i_allocator`, если он задан, иначе выделяет память в пуле `main`. В `_DEBUG` вызывается `memory::malloc_debug` с именем и номером строки 0, в остальных конфигурациях — `memory::malloc`. `emergency_initialization` задаёт `bytes = 0x232000`, имя `"gFastMem"`, `expansion_size = 0x2000`, `track_max = 0x19C`. Те же значения записывает нативный `0x00698FB0` по псевдокоду REA/Ghidra; исследованный `0x0060A020` вызывает его при сброшенном флаге инициализации. Это не устанавливает текущее состояние уже инициализированного игрового экземпляра.

Псевдокод `0x00609D20` соответствует `core_setup`: он очищает три таблицы и при успешном выделении первого блока с ненулевым размером расширения устанавливает `used` в `0x10`. При отказе выделения и ненулевом размере расширения показанный нативный путь разыменовывает нулевой указатель; при нулевом размере он отмечает объект инициализированным. Проектная версия оставляет инициализацию незавершённой и допускает повторную попытку. Это сопоставление по декомпиляции; машинный ABI и фактическое поведение в игре не проверены.

В проектной реализации `fast_mem::assign_to_free` возвращает успех после добавления блока в свободный список. `malloc(0)` возвращает `nullptr`; при неудачной инициализации или выделении памяти `malloc` также возвращает `nullptr`. Прежний вызов `HYPER_FAIL` при неудачном создании малого блока удалён. `free` пропускает нулевой указатель и нулевой размер; для остальных вызовов переданный размер должен соответствовать выделению. Расширение проверяет, что в нём помещаются заголовок и запрошенный блок. Эти защитные ветви добавлены по контракту проектного C++-кода. Возврат `nullptr` не доказывает, что вызывающие EASTL-контейнеры корректно обрабатывают нехватку памяти, особенно в production-сборке.

REA/Ghidra 12.2 сопоставляет вход `0x0060BA70` с выделением из `fast_mem`: вызов передаёт адрес экземпляра `0x00A99720`, а псевдокод выбирает список по размеру, снимает его голову и обнуляет возвращённую область. При нулевом размере и неудаче выделения видны отличия от проектных защитных ветвей; для малого блока нативный псевдокод показывает диагностический и аварийный путь, но точные инструкции этого пути не исследованы. Псевдокод внутреннего `0x0060A020` соответствует прежнему проектному алгоритму создания блока: выравнивающие заполнители добавляются до завершающего вызова `0x00609F50`. Последний соответствует `assign_to_free`: после успешного добавления слота он возвращает `1`, а при отказе помощника `0x006052F0` — `0`. Псевдокод `0x006052F0` показывает создание и связывание расширения с начальным смещением `0x10`; `0x00609F50` после этого размещает слот без повторной проверки выравнивания. Новая проектная проверка места и повторный расчёт смещения при расширении — осознанное отличие. Контракт `0x00609F50` (padding `0x10`, drain `0x20`, LIFO `(size-1)>>4`, large-free через `0x00476D70`/`memory::free` или `allocator_` vtable+4) сверён с `assign_to_free`; контракт `0x0060BA70` (`malloc`: `size<=0x400`, `create_block`/`0x00605240`, обнуление) сверён с `fast_mem::malloc`. Защитные отличия и внешние callee обоих входов зафиксированы в [fast_mem.cpp](../src/hyperlib/memory/fast_mem.cpp). `0x00698FB0` (`emergency_initialization`) совпадает побитово; `0x00609D20` (`core_setup`) совпадает по нормальному пути (обнуление таблиц, `core_alloc`, инициализация дескриптора и `inited_`), с двумя защитными выходами при `bytes_ < sizeof(block_desc)` и отказе `core_alloc`; `0x006052F0` (`split_or_expand`) и `0x0060A020` (`create_block`) закрыты по инструкционным листингам с сохранёнными намеренными отличиями `6d44afa` (capacity-check, post-init guard, pre-fit, salvage и учёт выравнивания нового блока); подробности и оговорки — в [очереди](RECONSTRUCTION_QUEUE.md). Псевдокод и сохранённый вызывающий участок не подтверждают полный ABI или поведение в игре.

Для степенных классов `create_block` проверяет доступное место вместе с выравнивающим заполнителем до размещения слота. Если требуется новый блок, она сначала сохраняет пригодный остаток в свободных списках и при успешном расширении заново вычисляет смещение. При несогласованном смещении, не кратном `0x10`, создание блока завершается отказом. Это обеспечивает запрошенное проектным кодом выравнивание **смещения внутри блока**; абсолютное выравнивание указателя зависит от адреса базового блока и отдельно не подтверждено. Полное соответствие нативному алгоритму и поведение изменения в игре не проверены.

Контракт `fast_mem::core_alloc` подтверждён статическим дизассемблером нативного `0x00605240..0x006052B2` канонического образа (листинг в `rea-temp/native_00605240.txt`): это `__thiscall` с `ret 8`, при нулевом `allocator_` (+0x324) вызывается `0x00477230(size, 0)` (`memory::malloc` с `create_allocation_params(main,false,false,0,0) == 0`), при ненулевом — vtable+0 (`ea_allocator::i_allocator::alloc`) с цепочкой `tag_value_pair`: `start_from_bottom(4, 1) → debug_name(1, debug_name) → none(0)`. Цепочка и порядок тегов совпадают с проектной реализацией; `_DEBUG`-ветка `memory::malloc_debug` остаётся проектным отличием. Для обычного инициализированного пула без override используется его `default_alignment`, который `initialize_pool` первоначально задаёт равным `0x10`; выбор другого пула или последующее изменение настройки может дать иное значение. Для внешнего EA-аллокатора тег выравнивания не передаётся. Значения полей игрового экземпляра не установлены; гарантия относительного смещения не доказывает абсолютное выравнивание слота на `0x20`, `0x40` или `0x80`.

Например, при размерах по умолчанию, пустых списках и успешном расширении 47 957 последовательных выделений класса `0x30` заполняют первый блок от смещения `0x10` до `0x232000`. Для следующего нового слота класса `0x80` рассмотренная цепочка нативного псевдокода проверяет прежнее кратное `0x80` смещение, затем расширяется и размещает слот по смещению `0x10`; проектная версия повторно выравнивает его до `0x80`. Это статический сценарий, а не наблюдение в игре; состояние конкретного игрового экземпляра не подтверждено.

`ea_allocator` в [ea_allocator.hpp](../src/hyperlib/memory/ea_allocator.hpp) описывает интерфейс `i_allocator` с `alloc`, `free`, `add_ref`, `release` и теги `none`, `debug_name`, `alignment`, `offset`, `start_from_bottom`. Это только интерфейс: [ea_allocator.cpp](../src/hyperlib/memory/ea_allocator.cpp) пуст.

### Раскладки и ASSERT_SIZE

Размеры, зафиксированные в исходниках:

- `memory::memory_pool_info` — `0x10` (ветка без `USE_HYPER_MEMORY`);
- `fast_mem::free_block` — `0x04`, `block_desc` — `0x10`, `alloc_desc` — `0x10`, сам `fast_mem` — `0x334`;
- `ea_allocator::tag_value_pair` — `0x0C`, `i_allocator` — `0x04`;
- `memory_pool::override_info` — `0x20`, `memory_pool` — `0x64` (обе только при отсутствии `USE_HYPER_MEMORY`);
- `slot_pool` — `0x30 + sizeof(slot_pool::entry)`, `slot_pool_manager` — `0x0C`;
- `streamer::barrier` — `0x10`, `info` — `0x08`, `disc_bundle` — `0x1C`, `disc_bundle::member` — `0x08`, `section` — `0x5C`, `position_entry` — `0x90`, сам `streamer` — `0x780`;
- `visible_section::pack` — `0x0C`, `boundary` — `0x38`, `drivable` — `0x14`, `loading` — `0x4C`, `elev_poly` — `0x40`, `textures` — `0x450`, `super` — `0x30`, `override_object` — `0x4C`, `used_in_section_info` — `0x634`, `overlay` — `0x3C`, `overlay::entry` — `0x06`, `bit_table` — `0x15E`, `user_info` — `0x1C`, `unallocated_user_info` — `0x08`, `group_info` — `0x08`, `manager` — `0x683C`;
- `parameter_map::quad8` — `0x04`, `quad16` — `0x08`, `accessor` — `0x1C`, `accessor_blend` — `0x24`, `accessor_blend_by_distance` — `0x34`, `header` — `0x24`, `layer` — `0x28`, `manager` — `0x08`;
- `track_path::zone` — `0x4C`, `barrier` — `0x18`, `zone_info` — `0x4C`, `manager` — `0x570`.

`memory_pool.hpp` задаёт точные смещения полей `buffer_block`, `free_block` и `alloc_block` для 32- и 64-битной раскладки. В `alloc_block` есть `size`, `requested_size`, `pool_number`, `magic_number`, `prepad`, `postpad`; при `TRACE_HEAP_ALLOCATIONS` вместо `postpad` хранятся `debug_line` и `debug_text`. `streamer::disc_bundle` и `visible_section::boundary`/`drivable`/`overlay` содержат массивы переменной длины (`members[1]`, `points[1]`, `visible_sections[1]`, `entries[1]`), поэтому фактический размер элемента зависит от счётчика и не равен `ASSERT_SIZE`.

### Владение

`memory::allocate<T>` выделяет память в пуле `main` с выравниванием `0x10` и выполняет placement-new; `memory::destroy<T>` вызывает деструктор и затем `memory::free`.

`frame_pool` владеет цепочкой `frame_buffer`, память под которую выделена через `memory::malloc`; `reset` оставляет первый буфер и освобождает остальные, `destroy` освобождает все. `slot_pool` владеет слотами цепочки: головной пул создаётся менеджером, `expand` добавляет новые пулы, `trim` освобождает пустые расширения через `memory::free`, а `delete_slot_pool` освобождает всю цепочку. `ts_memory_pool` владеет дополнительными `heap_buffer` из пула `main`, но не освобождает переданный извне `super_buffer_`; `close` освобождает только `heap_list_`.

Менеджер хранит пулы в intrusive-списке, а каждый пул отдельно связывает свои расширения через `slot_pool::next_`. При очистке расширений менеджер проходит именно список менеджера и вызывает `trim` для каждого пула. Это проектный inline-метод; зарегистрированный detour `0x004770C0` вызывает `slot_pool::trim` для одного пула. Соответствие обхода менеджера оригиналу пока не установлено. Код не доказывает потокобезопасности или пригодности повреждённого списка.

`new_slot_pool` создаёт пул без регистрации в менеджере; `create_slot_pool` добавляет его в список только после инициализации менеджера. Расширения тоже создаются через `new_slot_pool` и принадлежат цепочке исходного пула. `remove_slot_pool` при инициализированном менеджере сначала удаляет пул из списка, затем освобождает его цепочку; поэтому при активном менеджере переданный пул должен быть зарегистрирован. Прямой вызов `delete_slot_pool` для зарегистрированного пула оставит в списке недействительную ссылку.

По исследованному EXE вход `0x0046F400` снимает один слот с головы свободного списка и увеличивает счётчик занятых слотов. При пустом списке он возвращает `nullptr`; расширения и очистки памяти здесь нет. Активный адаптер вызывает для этого `malloc_fast`. Полный `malloc`, используемый другим входом `0x00477BE0`, учитывает флаги расширения и очистки. Проверенные нативные пути `0x00477740` и `0x004777A0` не обновляют поле, названное в проекте `most_alloc_count_`; поле сохранено для раскладки, его возможные внешние читатели не исследованы. Поведение адаптера в игре не проверено.

Вход освобождения `0x0046F420` принимает пул и адрес слота через стек; в исследованном теле при возврате в `EAX` остаётся адрес пула. C++-адаптер вызывает `free` и возвращает этот адрес. Для последовательного освобождения корректного выделенного слота результирующие ссылки и счётчик совпадают с исследованными нативными операциями, хотя порядок записей отличается. Двойное освобождение, посторонний адрес и одновременные обращения не поддерживаются; инструкции после отдельных вызовов в имеющейся выборке не изучены.

Нативный `0x0046F4C0` возвращает `0xFFFFFFFF`, если указатель на пул в `ECX` равен нулю. Адаптер проверяет его до вызова нестатического метода `get_slot_number`, сохраняя этот случай без обращения к методу через нулевой `this`. Для ненулевого пула вызывается проектная реализация поиска; поведение в игре не проверено.

У расширяемого пула шаг исходного блока должен совпадать с выровненным шагом блока, создаваемого фабрикой. Для невыровненного положительного шага, заданного напрямую конструктору, `expand` рассчитывает адрес последнего слота нового блока по шагу исходного и может записать ссылку по неверному адресу. Фабрика выравнивает шаг заранее; достижимость невыровненного исходного пула в игре не установлена.

Псевдокод `trim` по адресу `0x004770C0`, полученный REA/Ghidra 12.2 для исследованного EXE, показывает пересчёт занятости расширений по свободной цепочке, удаление свободных слотов освобождаемого блока из этой цепочки и исключение блока из списка расширений. Для корректной фабричной цепочки рассмотренная логика проекта соответствует этим фазам. Из-за различия `flush` в описанном выше примере нативный `trim` оставит расширение, а проектный удалит его как полностью свободное. Эта сверка основана на декомпиляции; поведение в игре не проверялось. Инструкционный листинг (`ev_f972353b...`, 126 инструкций, пакет `rea-temp/slot-pool-trim-2026-12-23.json`) уточнил фазы: в фазе 2 внешний цикл идёт по кандидату `b` (`base=0`), скан вперёд от `b` использует `b->slot_size_` как делитель, `s->slot_count_` как первую границу и `b->slot_count_` для `index+base`; при провале второй проверки — `break` к следующему кандидату; фаза 3 повторяет схему с `candidate=curr`, снимает `slot_total_`, перецепляет `prev->next_` и вызывает `0x00476D70(curr)` (`bFree`, в проекте `memory::free`). Проектная проверка принадлежности слота упрощена до собственного блока без signed `index>=0`/`(index+base)>=0` и nested-скана, что эквивалентно только для uniform layout; расхождение с `flush` (`e4ecb6e`) остаётся намеренным. Подробности и оговорки — в [slot_pool.cpp](../src/hyperlib/memory/slot_pool.cpp); локальные материалы — `rea-temp/slot-pool-trim-evidence.json` и `rea-temp/slot-pool-trim-2026-12-23.json`.

Фабрика `slot_pool_manager::new_slot_pool` отклоняет ненулевое число слотов при нулевом размере до выделения памяти. Пустой пул с нулевым размером остаётся допустимым; `get_slot_number` пропускает пустые блоки и блоки с нулевым шагом, не выполняя деление на ноль. Это защита проектной фабрики и поиска. Публичный конструктор по-прежнему требует корректных размера и достаточного хранилища, а повреждённую цепочку свободных слотов эти условия не исправляют. Оригинальные `0x00477540`, `0x0046F470` и `0x0046F4C0` в исследованном EXE таких проверок не показывают. Достижимость нулевого размера в игре не установлена. В `get_allocated_slot` результат `get_slot_number` проверяется до записи во временную таблицу, а при невалидном номере таблица освобождается. Это не проверяет действительность указателей, выравнивание по началу слота или отсутствие циклов в цепочке. `malloc_array` также отклоняет размер слота меньше ссылки до выделения; фабрика округляет положительный размер до выравнивания указателя, но прямой конструктор требует корректного размера. При нехватке свободных слотов и отключённом расширении `malloc` и `malloc_array` возвращают `nullptr`, как исследованные нативные пути. При этом проект может вывести предупреждение по флагу `warn_if_overflow`, а `last_slot` при отказе не изменяется.

Сброс расширенного пула в проекте намеренно формирует единую цепочку свободных слотов в голове. После `flush` все ранее выделенные слоты считаются свободными: старые указатели нельзя повторно передавать в `free`, даже если блок ещё не освобождён физически. Нативный `0x0046F470` строит отдельную цепочку в каждом блоке и не связывает блоки друг с другом. Это наблюдаемое статическое отличие: проектный аллокатор ищет свободные слоты через головную цепочку. Например, после сброса пула с одним исходным и одним добавленным слотом нативный `get_allocated_slot(0)` видит в головной цепочке только исходный слот и считает слот расширения занятым. Проектная реализация при объединённой цепочке возвращает `nullptr`. Это следствие разных инвариантов, а не подтверждённое игровое поведение; последствия в игре не проверялись. Проверка callers (`rea-temp/slot-pool-flush-callers-2026-12-23.json`, 71 запись) нашла только `0x0047759A` на свежем одиночном пуле и `0x0078205F` в деструкторе `0x00782050`, где сразу после flush цепочка блоков освобождается через `0x00477BD0`/`0x004778B0` без чтения `block->free_`; расширенность пула в момент flush статически не доказана. Контракт и оговорки зафиксированы в [slot_pool.cpp](../src/hyperlib/memory/slot_pool.cpp) и [очереди](RECONSTRUCTION_QUEUE.md).

`streamer` владеет памятью секций, выделенной из пула `streamer`; `unload_section` и `free_section_memory` возвращают её через `memory::free`. Указатели `sections`, `discs`, `barriers` и `the_info` указывают внутрь загруженных чанков загрузчика, а не являются собственностью стримера; `unloader` обнуляет их. Секция при `status == activated` дополнительно выгружает чанки через `loader::unload_chunks`.

## Нативные адреса и мосты

Адреса ниже записаны в проекте как абсолютные адреса 32-битного процесса. Это ссылки на глобальные объекты или функции игры, поверх которых построены C++-обёртки; применимость к конкретному EXE, его базовому адресу и модификациям не установлена. Где `.cpp` не реализует логику, а вызывает `call_function<...>(address)`, реконструирован только интерфейс вызова, но не тело нативной функции.

| Адрес/мост | Объект или функция | Файл |
|---|---|---|
| `0x00A84D00`, `0x00A84B18`, `0x00A84C20` | `memory::pools_`, `pool_infos_`, `pool_ptr_` (ветка без `USE_HYPER_MEMORY`) | [memory.hpp](../src/hyperlib/memory/memory.hpp) |
| `0x00A853A0`, `0x00A4E298`, `0x00A85374`, `0x00A8539C` | `initialized_`, `free_unused_buffers_`, `auto_verify_pool_integrity_`, `total_allocations_` | [memory.hpp](../src/hyperlib/memory/memory.hpp) |
| `0x00A99720` | `fast_mem::instance` | [fast_mem.hpp](../src/hyperlib/memory/fast_mem.hpp) |
| `0x00A87C68` | `slot_pool_manager::instance` | [slot_pool.hpp](../src/hyperlib/memory/slot_pool.hpp) |
| `0x00557F90`, `0x00557FF0`, `0x00558040`, `0x00557F80`, `0x00402850` | Мосты `frame_pool::allocate_buffers`, `free_buffers`, `reset_buffers`, `current_buffer_size`, `malloc_matrix` | [frame_pool.cpp](../src/hyperlib/memory/frame_pool.cpp) |
| `0x00B70650` | `streamer::instance` | [streamer.hpp](../src/hyperlib/streamer/streamer.hpp) |
| `0x00B68F68` | `streamer::section_table_memory_` размером `2800 / CHAR_BIT` | [streamer.hpp](../src/hyperlib/streamer/streamer.hpp) |
| `0x00B69CD0` | `visible_section::manager::instance` | [sections.hpp](../src/hyperlib/streamer/sections.hpp) |
| `0x00A72C2C`, `0x00A71C1C`, `0x00B69BE8`, `0x00A72C30` | `section_lod_offset`, `current_zone_number`, `zone_boundary_model`, `group_info_table` | [sections.hpp](../src/hyperlib/streamer/sections.hpp) |
| `0x00B75078`, `0x00A7AAF0`, `0x00B75058`, `0x00A8E96C`, `0x00A8E5D4`, `0x00A8E80C`, `0x00A7AB58`, `0x00B43130` | Статические ссылки на `accessor` (дождь, ветер, облака, реверберация, речь, эмбиент, туман, вспышки) | [parameter_map.hpp](../src/hyperlib/streamer/parameter_map.hpp) |
| `0x00B77A54`, `0x00B70E14`, `0x00B70DE0`, `0x00B437FC`, `0x00B437C8` | Статические ссылки на `accessor_blend_by_distance` | [parameter_map.hpp](../src/hyperlib/streamer/parameter_map.hpp) |
| `0x00B77D20`, `0x00B77D18` | `parameter_map::manager::initialized`, `instance` | [parameter_map.hpp](../src/hyperlib/streamer/parameter_map.hpp) |
| `0x00B70EA0` | `track_path::manager::instance` | [track_path.hpp](../src/hyperlib/streamer/track_path.hpp) |
| `0x007A2390` | Мост `track_path::manager::enable_barriers` | [track_path.cpp](../src/hyperlib/streamer/track_path.cpp) |
| `0x0079DC60` | Мост `track_path::manager::find_zone` | [track_path.cpp](../src/hyperlib/streamer/track_path.cpp) |

Реконструировано в C++: алгоритмы пулов, списки слотов, кадровый и потоковый пулы, разбор чанков видимости, состояние и фазы стримера, таблица номеров секций. Делегировано нативному коду: буферные функции `frame_pool`, включение барьеров и поиск зоны `track_path`. Тела этих функций и их побочные эффекты в исходниках не восстановлены.

## Владение, время жизни и потоки

`memory_pool` синхронизируется по-разному в зависимости от конфигурации: при `USE_HYPER_MEMORY` и `CONCURRENT_POOL_ACCESS` используется `std::mutex`; без `USE_HYPER_MEMORY` — `bmutex` через `LOCK_MUTEX`. При `USE_HYPER_MEMORY` без `CONCURRENT_POOL_ACCESS` блокировки в `allocate_memory` отсутствуют. `memory::pool_infos_` и выбор пула в `memory.cpp` отдельной блокировкой не защищены.

`fast_mem` содержит поле `locks_`, но в исходниках видно только его чтение в `split_or_expand`; реального захвата блокировки нет. `slot_pool`, `frame_pool`, `ts_memory_pool`, `parameter_map` и `visible_section::manager` собственных блокировок не показывают; `frame_pool::instance` и `slot_pool_manager::instance` глобальны.

`streamer` не содержит мьютексов. `wait_for_current_loading_to_complete` в цикле вызывает `handle_loading`, `loader::service_resource_loading` и `utils::thread_yield(8u)`. Загрузка файлов асинхронна: `load_section` и `load_disc_bundle` ставят файлы в очередь `file::add_queued_file`, а статические callbacks `section_loaded_callback_static` и `disc_bundle_loaded_callback_static` вызывают методы экземпляра. В каком потоке вызываются эти callbacks и безопасно ли параллельное обращение к стримеру, неизвестно.

Время жизни объектов между фазами: секция проходит `unloaded → allocated → loading → loaded → activated` и обратно при выгрузке. `jettison_section` может снять секцию с текущего набора, сохранив её в `jettisoned_sections[64]` до `unjettison_sections`. Указатели в `current_sections[256]` временны и очищаются в `remove_current_streaming_sections`.

## Нерешённое

- Какая комбинация `USE_HYPER_MEMORY`, `USE_HYPER_STREAMER`, `USE_HYPER_VISIBILITY`, `TARGET_64BIT`, `CONCURRENT_POOL_ACCESS`, `TRACE_HEAP_ALLOCATIONS` и `_DEBUG` соответствует конкретной сборке, неизвестно.
- Соответствие записанных адресов конкретной версии `NFSC.exe` и её базовому адресу не проверялось; в исходниках есть только числовые адреса для 32-битного процесса.
- [ea_allocator.cpp](../src/hyperlib/memory/ea_allocator.cpp) и [parameter_map.cpp](../src/hyperlib/streamer/parameter_map.cpp) пусты: реализация интерфейсов EA-аллокатора и карты параметров в этих файлах отсутствует.
- Политика выравнивания `fast_mem` сопоставлена с оригиналом только по псевдокоду: адрес базового блока, требования вызывающих сторон и параметры существующего игрового объекта не подтверждены. Обработка отказа выделения вызывающими контейнерами также не проверена в работе.
- Назначение массивов `track_`, `alloc_`, `avail_` и `track_max_` в `fast_mem` частично не прослеживается: заполнение `track_` в исходниках не показано.
- Для `ts_memory_pool` при `USE_HYPER_MEMORY` набор аргументов конструктора `override_info` в исходнике не совпадает с объявленной сигнатурой; какая конфигурация реально собирается, неизвестно.
- Семантика и владение данными в `parameter_map` (слои, `quad_data8`/`quad_data16`, `field_types`/`field_offsets`) не установлены: реализации нет.
- Поведение `track_path::find_zone` и `enable_barriers` определяется нативными функциями; реконструкция ограничена вызовом.
- Точное поведение `frame_pool::allocate_buffers`, `free_buffers`, `reset_buffers`, `current_buffer_size` и `malloc_matrix` в нативном коде не установлено.
- Согласованность данных между 32- и 64-битными раскладками `alloc_block` и `memory_pool` не проверялась сборкой.
