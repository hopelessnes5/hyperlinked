# hyperlib: gameplay, online, ui, utils

Документ описывает все файлы `.cpp`/`.hpp` в четырёх каталогах `src/hyperlib`: `gameplay`, `online`, `ui` и `utils`. Утверждения основаны только на текущем исходном коде; там, где смысл полей или параметров не установлен, явно указано «unknown».

## Назначение

Эти каталоги образуют слой `hyperlib` между игровым кодом и оригинальным исполняемым файлом:

- `gameplay` — обёртки над игровыми подсистемами: интерфейсы базы данных (`dal`), состояния игрового потока (`game_flow`), GPS-рендер (`gps`), состояние гонки (`g_race`), видеоролики (`movie`) и фоторежим (`photo`).
- `online` — состояние сетевой подсистемы (`trolli`).
- `ui` — HUD-хелпер (`feng_hud`).
- `utils` — файловые очереди, логирование, время/тикер, хеш-таблицы и бинарный мьютекс.

Большая часть `.cpp` — тонкие мосты: функция-обёртка вызывает оригинальную функцию по абсолютному адресу через `call_function<...>(address)`. Часть `.cpp` пуста, и тогда вся информация сосредоточена в заголовке.

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
| --- | --- | --- |
| [dal.hpp](../src/hyperlib/gameplay/dal.hpp) | Интерфейс доступа к игровой базе данных и менеджер интерфейсов | `dal`, `dal::i_dal`, `i_dal::i_id`, `dal::manager`, `ASSERT_SIZE(dal::manager, 0x54)` |
| [dal.cpp](../src/hyperlib/gameplay/dal.cpp) | Пустой модуль: только включение заголовка и пустое `namespace hyper` | — |
| [game_flow.hpp](../src/hyperlib/gameplay/game_flow.hpp) | Состояния игрового потока и менеджер смены состояний | `game_flow`, `game_flow::state`, `game_flow::manager`, `ASSERT_SIZE(..., 0x24)` |
| [game_flow.cpp](../src/hyperlib/gameplay/game_flow.cpp) | Пустой файл (0 строк) | — |
| [gps.hpp](../src/hyperlib/gameplay/gps.hpp) | Объявление GPS-рендера | `gps::render(const view::instance&)` |
| [gps.cpp](../src/hyperlib/gameplay/gps.cpp) | Реализация проверки гейта GPS-рендера | `gps::render` (`0x0042ADF0`) → `0x0041E5C0` |
| [g_race.hpp](../src/hyperlib/gameplay/g_race.hpp) | Данные гонщика и состояние гонки | `racer_info`, `g_race`, `g_race::mode`, `g_race::context`, `g_race::status`, `g_race::status::play_mode` |
| [g_race.cpp](../src/hyperlib/gameplay/g_race.cpp) | Запросы состояния гонки | `is_drift`, `is_checkpoint`, `is_racing`, `is_in_pursuit` |
| [movie.hpp](../src/hyperlib/gameplay/movie.hpp) | Интерфейс «разрешено ли сообщение об отключении» и состояние ролика | `unplug_allowable`, `movie`, `movie::status`, `ASSERT_SIZE(movie, 0x15C)` |
| [movie.cpp](../src/hyperlib/gameplay/movie.cpp) | Проверка, проигрывается ли ролик | `movie::is_playing` |
| [photo.hpp](../src/hyperlib/gameplay/photo.hpp) | Фоторежим: состояние, слушатель, режим | `photo`, `photo::state`, `photo::listener`, `photo::mode`, `ASSERT_SIZE(photo::mode, 0x14)` |
| [photo.cpp](../src/hyperlib/gameplay/photo.cpp) | Чтение состояния и запуск снимка | `photo::mode::get_state`, `photo::mode::take_photo` (`0x00743380`) |
| [trolli.hpp](../src/hyperlib/online/trolli.hpp) | Сетевое состояние и матрица камеры | `trolli`, `use_matrix`, `camera_matrix`, `disable_communication`, `instance` |
| [trolli.cpp](../src/hyperlib/online/trolli.cpp) | Пустой файл (0 строк) | — |
| [feng_hud.hpp](../src/hyperlib/ui/feng_hud.hpp) | Объявление HUD-хелпера | `feng_hud::should_rvm_be_visible` |
| [feng_hud.cpp](../src/hyperlib/ui/feng_hud.cpp) | Мост к оригинальной проверке видимости | `should_rvm_be_visible` → `0x005E3D60(1u)` |
| [file.hpp](../src/hyperlib/utils/file.hpp) | Очередь асинхронного чтения файлов | `file`, `queued_file_status`, `queued_file_params`, `queued_file`, `queued_file_bundle` |
| [file.cpp](../src/hyperlib/utils/file.cpp) | Установка приоритета и постановка файла в очередь | `set_queued_file_min_priority`, `add_queued_file` → `0x006B48B0` |
| [logging.hpp](../src/hyperlib/utils/logging.hpp) | Логирование в консоль/файл и макросы каналов | `logging`, `logging::ptr_type`, `PRINT_*` |
| [logging.cpp](../src/hyperlib/utils/logging.cpp) | Реализация инициализации, освобождения и вывода логов | `logging::init`, `logging::free`, `logging::log` |
| [utils.hpp](../src/hyperlib/utils/utils.hpp) | Время/тикер, поиск по хеш-таблицам, бинарный мьютекс | `utils`, `bmutex`, `bmutex::deadlock`, `LOCK_MUTEX` |
| [utils.cpp](../src/hyperlib/utils/utils.cpp) | Реализация тикера, времени и поиска по хеш-таблицам | `init_ticker`, `get_ticker`, `get_ticker_difference`, `get_real_time`, `get_world_time`, `get_render_time`, `thread_yield`, `scan_hash_table_key16/32` |

## Контракты и инварианты

### `dal`

`dal::i_dal` — чистый интерфейс: виртуальный деструктор и набор чисто виртуальных операций над «типом» (`std::int32_t type`) с тремя дополнительными параметрами `a1..a3` (их смысл unknown). Операции: `is_interface_valid`, `get_floating`, `set_floating`, `increment_floating`, `decrement_floating`, `get_integer`, `set_integer`, `increment_integer`, `decrement_integer`, `get_string`, `set_string`, `default_integer`, `default_floating`. Поле `i_id id` хранится в конце интерфейса.

`dal::manager` наследуется от `i_dal` и содержит массив `interfaces[0x12]` (18 указателей, по числу значений `i_id` от `i_template` до `i_online`), флаг `is_initialized` и статическую ссылку `instance`, отображённую на `0x00A8AD30`. `ASSERT_SIZE(dal::manager, 0x54)` фиксирует: 18 указателей (0x48) + `bool is_initialized` (1 байт) + выравнивание/хвост до 0x54. Порядок `i_id` и порядок слотов `interfaces` предполагаются соответствующими по перечислению, но явного кода, который это связывает, в файлах нет (unknown).

### `game_flow`

`game_flow::state` задаёт числовые значения: `none=0x0`, `loading_frontend=0x1`, `unloading_frontend=0x2`, `in_frontend=0x3`, `loading_region=0x4`, `loading_track=0x5`, `racing=0x6`, `unloading_track=0x7`, `unloading_region=0x8`, `exit_demo_disc=0x9`.

`game_flow::manager` хранит указатели на одиночную и циклическую функции вместе с их именами и параметром, флаг ожидания колбэка, имя и фазу колбэка, а также `current_state`. `ASSERT_SIZE(..., 0x24)` фиксирует раскладку (6 указателей/полей + `bool` + `int` + `state`). `instance` отображён на `0x00A99B9C`.

### `gps`

`gps::render` принимает `const view::instance&` (тип из `hyperlib/renderer/view.hpp`) и не возвращает значения. Тело `0x0042ADF0` (`ev_c8660728...`, `0x42ADF0..0x42AE04`) проверяет `[0x00A83E3C]`: при нуле сразу выходит, иначе вызывает `0x0041E5C0` как `thiscall` с `ECX = [0x00A83E3C]` и одним аргументом `view` (`RET 0x4`). Само тело `0x0041E5C0` (`ev_9a9691c6...`) не переносилось и остаётся нативным вызовом. Сборка, тесты и игра не проверялись.

### `g_race`

`racer_info` — непрозрачный блок `char data[0x384]`; `ASSERT_SIZE(racer_info, 0x384)`. Внутренняя структура unknown.

`g_race::mode` перечисляет `none`, `grip`, `high_speed_challenge`, `drag`, `drift`, `count`. `g_race::context` — `quick_race`, `online`, `challenge`, `career`.

`g_race::status` содержит `play_mode` (`roaming`, `racing`), буфер `vtables[0x18]`, массивы `racer_infos[30]` и `lazy_rankings[30]`, `racer_count`, `race_handicap`, `is_loading`, `mode`, `context`, `race_type_source` (+0x6A1C) и непрозрачный `data[0x55AC]`. `ASSERT_SIZE(g_race::status, 0xBFCC)` фиксирует общий размер. `instance` — указатель по `0x00A98284` (то есть возможен `nullptr`, что и проверяет `is_racing`).

В фильтре отражателей `00750969` проверки `is_drift` (`0047AA00`) и `is_checkpoint` (`0061AAF0`) заново читают `instance`. Если его или `race_type_source` нет, результат ложный. Иначе `006136A0` получает источник через ECX и возвращает тип в EAX. Сравнение идёт с 11 для drift и 6 для checkpoint. Это отдельные идентификаторы, значения `g_race::mode` здесь неприменимы.

`006136A0` (`ev_eec2488b...`, `0x6136A0..0x61370A`, 107 байт, 33 инструкции) в [g_race.cpp](../src/hyperlib/gameplay/g_race.cpp) восстановлен как `get_race_type(void* source)`. Прямой путь: если `[source+4] != 0`, возвращается `MOVSX EAX, byte ptr [EAX+0x2B]` того объекта. Если `[source+4] == 0`, вызываются `0x0063C3C0(source)`, затем `0x00463A80(ECX=[source+8], 0x0F6BCDE1, 0)`; при нулевом результате вызывается `0x00678410(4)` без проверки на null. Первый DWORD результата — указатель на имя гонки; нативный `0x00471280` сравнивает его с именем из таблицы `0x00A61180` (17 пар `{const char*, int32}`, 0 означает совпадение). Тип первой подходящей записи возвращается, иначе `-1`. Четыре внешних помощника остаются нативными вызовами; таблица читается по исходному адресу `0x00A61180`, поэтому указатели имён совпадают с EXE. Если `0x00463A80` и `0x00678410` обе вернут null, C++ падает на чтении первого DWORD, как и оригинал (`MOV EDI,[EAX]`). Сборка, тесты и игра не проверялись.

`is_racing` требует существующего экземпляра и `mode == play_mode::racing`. По `007509D9` запрос погони начинает с нуля и вызывает `dal::manager::instance.get_integer(0x2B02, in_pursuit, -1, -1, -1)`. Если DAL оставляет выход без записи, погоня считается неактивной.

### `movie`

`unplug_allowable` — интерфейс с чисто виртуальным `is_unplug_message_allowed()` и виртуальным деструктором. `movie` наследует его, добавляет `status` (`completed`, `interrupted`, `error`, `starting`, `shutting`, `playing`, `count`) и `is_playing()`. `is_playing` истинно, когда `curr_status_` находится в диапазоне от `starting` до `playing` включительно (по порядку перечисления).

Раскладка `movie` (private-поля): `volume_`, `buffer_size_`, `active_controller_`, `movie_id_`, `idk_` (unknown), `preload_`, `sound_`, `loop_`, `pal_`, `name_[0x100]`, `paused_`, `curr_status_`, `live_status_`, `data_38_[0x34]` (unknown). `ASSERT_SIZE(movie, 0x15C)`. `instance` — указатель по `0x00A97BB4`.

### `photo`

`photo::state` — `none`, `initializing`, `initialized`. `photo::listener` объявляет чисто виртуальный `on_photo_ready()`. `photo::mode` содержит `state_`, `span<char> buffer_`, `listener* listener_`, `void* buffer_handle_`; `ASSERT_SIZE(photo::mode, 0x14)`. `get_state` просто возвращает `state_`; `take_photo` переносит тело `0x00743380` (`ev_e719486a...`): `CALL 0x0073BD20(this)`, затем загрузка `[this+0xC]`, запись `[this+0] = 2` (`initialized`), чтение vptr и вызов слота `+0` с `ECX = [this+0xC]` (диспетчеризация через сырой vtable, т.к. `photo::listener::on_photo_ready()` приватна); проверок на null нет, `0x0073BD20` остаётся нативным помощником. `instance` отображён на `0x00B479DC`.

### `trolli`

`trolli` содержит четыре `volatile std::uint32_t`: `use_matrix`, `Pad1`, `Pad2`, `Pad3`, затем `matrix4x4 camera_matrix`. Назначение `Pad1..Pad3` unknown. `instance` — объект по `0x00A8AB10`. В нативном setter камеры значение по `0x00A9E6BC` читается как 32-битное; проект представляет его как `disable_communication`. Отдельное 32-битное значение `0x00A8ABB4` setter условно переводит в 1 при использовании внешней матрицы и в 0 при использовании переданной матрицы; его владелец и другие потребители неизвестны. `volatile` указывает на возможный доступ из нескольких потоков, но фактическая синхронизация в файлах не показана (unknown).

### `feng_hud`

`should_rvm_be_visible()` — статическая функция без параметров. Собственное тело перенесено из `0x005E3D60` (`ev_c1bc014b...`, `0x5E3D60..0x5E3D99`; native не читает стековых аргументов, прежний вызов с `1u` был лишним): если `[0x00A9FF64] == 0`, вернуть `false`; затем загрузить `object = [[0x00A9FF5C]]` (без проверки нуля указателя `[0x00A9FF5C]`, как в оригинале); если `object == 0`, вернуть `false`; вызвать виртуальный слот `[vtable+0x20]` у `object`; при нулевом результате вернуть `false`; снова вызвать слот `+0x20` у `object`, затем вызвать `+0x20` у полученного объекта (нулевой результат второго вызова не проверяется и приведёт к чтению по нулю, как в оригинале); вернуть `(AL != 0)`. Конкретные классы не установлены, диспетчеризация изолирована в `call_hud_virtual_0x20`. Сборка, тесты и игра не проверялись.

### `file`

`queued_file_status` — `waiting=0x0`, `reading=0x1`, `done=0x2`, `error=0x3`.

`queued_file_params`: `priority`, `block_size`, `compressed`, `uncompressed_size`; `ASSERT_SIZE(..., 0x10)`.

`queued_file` наследует `linked_node<queued_file>` и содержит `buffer`, `filename`, `file_pos`, `num_bytes`, `num_read`, `params`, три указателя колбэка (`callback_function`, `callback_param`, `callback_param2`), `callback_mode_use_param2`, `handle`, `status`, `start_read_time`; `ASSERT_SIZE(..., 0x48)`.

`queued_file_bundle`: `read_buffer`, `read_buffer_bot`, `read_buffer_top`, `num_bytes_queued`, `memory_pool_number`, `queued_file_count`, `queued_files[10]`; `ASSERT_SIZE(..., 0x3C)`. Инвариант вместимости: не более 10 элементов на бандл (по размеру массива).

Статические переменные: `default_queued_file_priority` по `0x00A62EC8`, `min_queued_file_priority` по `0x00A99680`. `set_queued_file_min_priority` пишет во вторую напрямую. `add_queued_file` принимает буфер, имя, позицию, число байт, колбэк `void(*)(void*, bool)`, параметр колбэка и параметры очереди, и делегирует оригиналу.

Предварительный контракт `0x006B48B0` (`ev_bba45915...`, `0x6B48B0..0x6B49D3`, `__cdecl`, 7 стековых аргументов, SEH-кадр `0x9A5CDB`): фильтр `0x00471AF0("Sound_Speech_CopSpeech_big" @0x9E3080, filename)`; при ненулевом результате аллокатор `0x006B2250(filename, 1, 1)` — при нуле тихий возврат, иначе `[obj+0x10] = file_pos`, при знаковом `[obj+0x0C] >= 0` вызывается `0x006B00A0`, затем при знаковом `[obj+0x20] <= 0` вызываются `0x006AA230` и `0x0046F420([0x00A996A0], obj)`, а при `> 0` ставится `[obj+0x1C] = 1`. При нулевом результате фильтра вызывается `0x00477BE0([0x00A9968C])` и (если ненулевой) `0x006B43E0` со всеми семью аргументами; результат **безусловно** вставляется в intrusive-список по `0x00A99C44`/`0x00A99C40`, включая нулевой результат (аварийная ветвь оригинала, не маскируется). Тела перечисленных помощников, тип `obj` и точное отображение слотов для `0x006B00A0` не установлены, поэтому нативный мост сохранён. Сборка, тесты и игра не проверялись.

### `logging`

`logging` — полностью статический класс. `ptr_type` индексирует массив `pointers_[count]`: `console_out`, `console_in`, `file_out`. Приватное состояние: `std::mutex mutex_`, `FILE* pointers_[...]`, `char buffer_[1024 + 1]`, а на Windows ещё `HANDLE handle_` и `DWORD mode_`.

Инварианты реализации:
- все публичные операции (`init`, `free`, `log`) берут `std::lock_guard` на одном статическом мьютексе, поэтому они сериализованы;
- `init` при `allocate_console` вызывает `AllocConsole`, перенаправляет `stdout`/`stdin` через `freopen_s` на `CONOUT$`/`CONIN$` (с `assert` на код ошибки), задаёт заголовок `"Need for Speed: Carbon (Debug Console)"`, кодовую страницу `CP_UTF8`, включает `ENABLE_VIRTUAL_TERMINAL_PROCESSING | DISABLE_NEWLINE_AUTO_RETURN` и снимает `ENABLE_QUICK_EDIT_MODE`; при `pause` читает `std::cin`;
- если `path != nullptr`, файл открывается `fopen_s(..., "ab")` (дозапись в бинарном режиме);
- `log` ничего не делает, если не открыты ни `console_out`, ни `file_out`; форматирует через `vsnprintf` в `buffer_`;
- смещение `strstr(buffer, "] ") + 2` отрезает цветовой код и имя канала для «внешнего» вывода; результат передаётся в `OutputDebugStringA`, в консоль печатается полный `buffer` через `printf("%s")`, в файл — только `offset` через `fprintf` с последующим `fflush`;
- `free` восстанавливает режим консоли и закрывает все ненулевые указатели, обнуляя их.

Макросы: `PRINT_ENVIRONMENT_NEW_LINE` (`"\r\n"` на Windows, иначе `"\n"`), `PRINT_IMPLEMENTATION(COLOR, CHANNEL, MESSAGE, ...)`, `PRINT_TRACE` (только `_DEBUG`, иначе пусто), `PRINT_DEBUG` (только не `BUILD_PRODUCTION`, иначе пусто), `PRINT_INFO`, `PRINT_WARNING`, `PRINT_FATAL`.

### `utils` и `bmutex`

`utils` — статический класс: `init_ticker`, `get_ticker`, две перегрузки `get_ticker_difference`, `get_real_time`, `get_world_time`, `get_render_time`, `zero_buffer`, `thread_yield`, `scan_hash_table_key16`, `scan_hash_table_key32` и шаблон `sort(T* ptr, size_t count, Compare comparer)`, который вызывает `std::sort(ptr, ptr + count, comparer)`.

`get_real_time` возвращает `global::real_time_packed * 0.00025f`, `get_world_time` — `global::world_time_packed * 0.00025f` (тип полей `global` из `global_vars.hpp`; множитель `0.00025f` — эмпирическая константа). `get_render_time` выбирает `get_real_time()` в состоянии `in_frontend` и `get_world_time()` в остальных состояниях.

Тикер (REA/Ghidra 12.2, канонический образ `NFSC.exe` с SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`):

* `init_ticker` — обёртка над `0x0046CE30`, которая принимает `float period`. Все шесть нативных вызовов (`0x46CF0B`, `0x46CFEB`, `0x4730F5`, `0x4731AB`, `0x6B7667`, `0x9B2905`) пушат `0x476A6000` (`60000.0f`); прежний C++-вызов без аргумента читал чужой стек, поэтому обёртка исправлена на `call_function<void(__cdecl*)(float)>(0x0046CE30)(60000.0f)`. Собственное тело не перенесено (статус `studied`): натив делит `1000.0f` на частоту `FILD qword`, хранит `FST float`, затем в x87 extended считает `2^31 * a`, удваивает в цикле с `FCOM`/`JP` и в конце делает `FSTP float`; перенос на обычной C++-арифметике требует отдельного доказательства точности и обработки NaN-ветвей (`JNP`/`JP`).
* `get_ticker` — собственное тело `0x0046CEC0`: `QueryPerformanceCounter`, затем `__allshr` (`0x0087EDF0`) сдвигает знаковое 64-битное значение арифметически на `CL` из dword `0x00A8534C` (старшие 24 бита игнорируются; при `CL >= 64` результат — знаковое расширение) и возвращает младшие 32 бита.
* `zero_buffer` — собственное тело `0x00678410` (`ev_4730985b...`, `0x678410..0x678415`): `MOV EAX,0x00A989D8; RET`; аргумент `size` игнорируется, возвращается статический нулевой буфер `0x00A989D8`. Используется в `g_race.cpp`, `time_of_day.cpp` и `vehicle_render_conn.cpp`.
* `thread_yield` — собственное тело: `0x0046D0E0` — `JMP`-thunk на `0x0088C933`, который вызывает `SleepEx(ms, TRUE)`.
* Обе перегрузки `get_ticker_difference` (`0x0046CEF0` и `0x00473170`) остаются мостами к оригиналу (статус `studied`): натив возвращает `float10` в `ST0` и умножает в x87 extended, тогда как C++-сигнатура возвращает `float`; перенос округлял бы результат иначе.

`scan_hash_table_key16/32` реализуют бинарный поиск по таблице записей фиксированного размера `entry_size`, читая ключ по смещению `key_offset`. Предварительная проверка: `table_ptr != nullptr`, `table_size != 0` и `key_offset + sizeof(std::uint32_t) <= entry_size`; иначе возвращается `nullptr`. Для 16-битной версии ключ читается как `std::uint16_t`, но проверка границ использует `sizeof(std::uint32_t)`; это фактическое поведение кода. При совпадении выполняется откат назад по соседним записям с тем же ключом и возвращается первая (наименьший адрес) из них. Середина вычисляется как `start + ((end - start) >> 1)` во избежание переполнения; `end` и `start` имеют знаковый тип (`signed_t = std::make_signed_t<size_t>`).

`bmutex` содержит приватные `bmutex* mutex` (unknown: в показанном коде не используется) и `CRITICAL_SECTION cs`. `create()` вызывает `InitializeCriticalSection`, `destroy()` — `DeleteCriticalSection`. Вложенный `deadlock` — RAII-объект: конструктор вызывает `EnterCriticalSection(&mtx.cs)`, деструктор — `LeaveCriticalSection(&this->ref_.cs)`; копирование и перемещение запрещены. Макрос `LOCK_MUTEX(X)` создаёт `hyper::bmutex::deadlock __dead_lock(X)`.

## Нативные адреса и мосты

Ниже перечислены абсолютные адреса, встречающиеся в исходниках, и то, что реконструировано в исходном коде на их месте. Адреса относятся к оригинальному исполняемому файлу; в репозитории они используются как цели `call_function<...>(address)` или как `reinterpret_cast` для глобальных объектов. Семантика оригинальных функций за пределами сигнатуры в этих файлах не раскрыта (unknown).

| Адрес | Где | Что сделано в исходнике |
| --- | --- | --- |
| `0x00A8AD30` | [dal.hpp](../src/hyperlib/gameplay/dal.hpp) | `dal::manager::instance` — ссылка на менеджер |
| `0x00A99B9C` | [game_flow.hpp](../src/hyperlib/gameplay/game_flow.hpp) | `game_flow::manager::instance` |
| `0x0042ADF0` | [gps.cpp](../src/hyperlib/gameplay/gps.cpp) | `gps::render` — собственное тело (гейт `0x00A83E3C`, вызов `0x0041E5C0`) |
| `0x0041E5C0` | [gps.cpp](../src/hyperlib/gameplay/gps.cpp) | `__thiscall`-рендер GPS, вызываемый из `gps::render` |
| `0x00A98284` | [g_race.hpp](../src/hyperlib/gameplay/g_race.hpp) | `g_race::status::instance` (указатель) |
| `0x006136A0` | [g_race.cpp](../src/hyperlib/gameplay/g_race.cpp) | `get_race_type(void* source)` — собственное тело (прямой путь + fallback через таблицу), из `matches_race_type`; внешние `0x0063C3C0`, `0x00463A80`, `0x00678410`, `0x00471280` и таблица `0x00A61180` используются по исходным адресам |
| `0x00A97BB4` | [movie.hpp](../src/hyperlib/gameplay/movie.hpp) | `movie::instance` (указатель) |
| `0x00B479DC` | [photo.hpp](../src/hyperlib/gameplay/photo.hpp) | `photo::mode::instance` |
| `0x00743380` | [photo.cpp](../src/hyperlib/gameplay/photo.cpp) | `photo::mode::take_photo` — собственное тело (`0x0073BD20` + `state_=2` + слот `+0` у `listener_`) |
| `0x00A9E6BC` | [trolli.hpp](../src/hyperlib/online/trolli.hpp) | `trolli::disable_communication` |
| `0x00A8AB10` | [trolli.hpp](../src/hyperlib/online/trolli.hpp) | `trolli::instance` |
| `0x005E3D60` | [feng_hud.cpp](../src/hyperlib/ui/feng_hud.cpp) | `feng_hud::should_rvm_be_visible` — собственное тело (гейт `0x00A9FF64`, объект `[[0x00A9FF5C]]`, тройной вызов слота `[vtable+0x20]`) |
| `0x00A62EC8` | [file.hpp](../src/hyperlib/utils/file.hpp) | `file::default_queued_file_priority` |
| `0x00A99680` | [file.hpp](../src/hyperlib/utils/file.hpp) | `file::min_queued_file_priority` |
| `0x006B48B0` | [file.cpp](../src/hyperlib/utils/file.cpp) | `file::add_queued_file` — вызов оригинала |
| `0x0046CE30` | [utils.cpp](../src/hyperlib/utils/utils.cpp) | `utils::init_ticker` — вызов оригинала с `60000.0f` (исправлен пропущенный аргумент) |
| `0x0046CEC0` | [utils.cpp](../src/hyperlib/utils/utils.cpp) | `utils::get_ticker` — собственное тело (QPC + сдвиг по `CL` из `0x00A8534C`) |
| `0x00473170` | [utils.cpp](../src/hyperlib/utils/utils.cpp) | `utils::get_ticker_difference(start)` — вызов оригинала (`float10` в `ST0`) |
| `0x0046CEF0` | [utils.cpp](../src/hyperlib/utils/utils.cpp) | `utils::get_ticker_difference(start, end)` — вызов оригинала (`float10` в `ST0`) |
| `0x0046D0E0` | [utils.cpp](../src/hyperlib/utils/utils.cpp) | `utils::thread_yield` — собственное тело (`SleepEx(ms, TRUE)`) |
| `0x00678410` | [utils.cpp](../src/hyperlib/utils/utils.cpp) | `utils::zero_buffer(size)` — константный указатель `0x00A989D8` |

Реконструировано в исходнике полностью (без нативного вызова): `movie::is_playing`, `photo::mode::get_state`, `g_race::status::is_racing`, `file::set_queued_file_min_priority`, `utils::get_real_time`, `utils::get_world_time`, `utils::get_render_time`, `feng_hud::should_rvm_be_visible`, `utils::get_ticker`, `utils::zero_buffer`, `utils::thread_yield`, `utils::scan_hash_table_key16`, `utils::scan_hash_table_key32`, весь `logging` и весь `bmutex`. `gps::render` имеет собственное тело `0x0042ADF0`, но вызывает внешний нативный `0x0041E5C0`; `photo::mode::take_photo` имеет собственное тело `0x00743380`, но вызывает внешний нативный `0x0073BD20` (тела помощников не переносились). Реконструировано как мост: `file::add_queued_file`, `utils::init_ticker` (с исправленным аргументом `60000.0f`), обе перегрузки `get_ticker_difference`. Независимое ревью ревизии `get_ticker`/`thread_yield`/`init_ticker` — PASS после маски `CL` и порядка чтения `current` в `frame_pool` (субагент `ses_d41e82456ffejqmNsBsrfxWj9E`, модель запрошена `opencode/iceman-free`); сборка, тесты и игра не проверялись. `is_drift` и `is_checkpoint` содержат собственные проверки с общим `get_race_type`, который повторяет тело `006136A0` (внешние помощники и таблица `0x00A61180` — нативные данные). `is_in_pursuit` использует и мост через `dal`, и собственную проверку результата.

## Владение, время жизни, потоки

- `dal::manager::instance` и `game_flow::manager::instance` — ссылки на глобальные объекты по фиксированным адресам; владение внешнее (оригинальный процесс). `dal::manager` содержит сырые указатели `interfaces[0x12]` без показанного освобождения.
- `g_race::status::instance`, `movie::instance` и `photo::mode::instance` объявлены как указатели или ссылка на фиксированные адреса; `is_racing` явно терпит `nullptr`, значит время жизни `g_race::status` не гарантировано на протяжении всего вызова.
- `photo::mode` хранит сырой `listener*` и `void* buffer_handle_`; владение и освобождение в этих файлах не показаны (unknown).
- `trolli::instance` — глобальный объект; поля объявлены `volatile`, что предполагает межпоточный доступ, но механизм синхронизации не определён.
- `file::queued_file` наследует `linked_node<queued_file>` (интрузивный список); буферы, имена и колбэки передаются сырыми указателями, владение ими здесь не устанавливается (unknown).
- `logging` защищён одним статическим `std::mutex`; это единственный явно показанный механизм синхронизации в подборке.
- `bmutex` оборачивает Windows `CRITICAL_SECTION`: `create`/`destroy` управляют временем жизни секции, `deadlock` обеспечивает RAII-захват/освобождение. Поле `bmutex* mutex` не используется в показанных определениях.
- `utils::sort` не владеет памятью: принимает указатель и количество.

## Нерешённое

- Смысл параметров `a1..a3` во всех методах `dal::i_dal` и значение типа `0x2B02` в `is_in_pursuit` — unknown.
- Внутренняя структура `racer_info::data[0x384]`, `g_race::status::data[0x55AC]`, `g_race::status::vtables[0x18]` и `movie::data_38_[0x34]` — unknown.
- Назначение полей `movie::idk_`, а также точная семантика `curr_status_` против `live_status_` — unknown.
- Смысл `Pad1..Pad3` и фактическое использование `use_matrix`/`camera_matrix` в `trolli` — unknown; реальная потокобезопасность не показана.
- Что именно означает «rvm» в `feng_hud::should_rvm_be_visible` (вероятно, render-vehicle-mirror, но в коде это не подтверждено), классы объектов `[0x00A9FF64]`/`[[0x00A9FF5C]]` и смысл виртуального слота `+0x20` — unknown; прежний аргумент `1u` в оригинал не передавался (у `0x005E3D60` нет стековых параметров).
- Точная схема выравнивания `dal::manager` внутри `0x54` и соответствие слотов `interfaces` значениям `i_id` — не показаны в коде.
- Судьба `bmutex::mutex` и отличие `bmutex` от стандартного мьютекса — unknown.
- Поведение оригинальных функций по адресам из таблицы за пределами их сигнатур — unknown; документация фиксирует только то, как исходник к ним обращается.
- `utils::get_ticker_difference` в оригинале возвращает `float10` в `ST0`, а C++-обёртка типизирована как `float`; если компилятор материализует результат в `float` между вызовами, точность отличается от нативной цепочки x87 extended. Собственное тело `init_ticker` не переносилось из-за той же точности x87 и double-rounding при `FDIVR`/`FST`; оба адреса имеют статус `studied`.
