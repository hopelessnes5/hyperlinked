# Возможная структура исходного движка Black Box NFS

## Задача и пределы вывода

Эта заметка собирает публичные декомпиляции и реверс-материалы по NFS эпохи Black Box, чтобы оценить, как мог быть организован проект до компиляции. Полный исходный код NFSC PC здесь не обнаружен. Публичный код соседних игр — декомпиляция, реверс-обёртки, SDK или статическая рекомпиляция; ни один из этих видов материала сам по себе не является исходником Carbon PC.

Используются три уровня уверенности:

| Метка | Значение |
|---|---|
| **Наблюдение** | Файл, имя модуля, цель сборки или поведение прямо видны в указанном публичном артефакте. |
| **Вывод** | Объяснение, которое хорошо согласуется с несколькими наблюдениями, но не подтверждено исходниками Carbon PC. |
| **Гипотеза** | Возможная часть архитектуры до компиляции, требующая проверки по NFSC.exe или более прямому источнику. |

Терминология также не закрыта. В публичной декомпиляции Most Wanted корневое дерево кода называется `Speed`, а `EAGL4Anim` перечислен как отдельная подсистема. В каталогах и публикациях весь движок часто называют EAGL. В этой заметке `Speed` обозначает наблюдаемое имя дерева/системы в декомпиляции, а `EAGL4Anim` — наблюдаемое имя анимационного модуля; название всего движка не считается установленным.

## Найденные материалы

| Игра и версия | Что найдено | Что позволяет изучить | Ограничение |
|---|---|---|---|
| NFS: Most Wanted, несколько платформ и версий | [WIP 1:1 decompilation](https://github.com/dbalatoni13/nfsmw), build manifest [`configure.py`](https://github.com/dbalatoni13/nfsmw/blob/main/configure.py) и дерево `src/Speed`; локальный клон `F:\repos\nfsmw` | Имена исходных единиц, крупные подсистемы, вариантность по платформам, часть структур и matching-разбиение по объектам | Это проект декомпиляции/сопоставления, не архив исходников EA. Его структура не доказывает точный состав Carbon PC. |
| NFS: Most Wanted, PC retail (реверс/документация) | [NFSMW Reverse-Engineering Project](https://github.com/s-b-repo/nfsmw-2005-re); локальный клон `F:\repos\nfsmw-2005-re`; установленная игра `O:\NFS MW\speed.exe` (6 029 312 B, SHA-256 `325304a2cdd5d1d5789c09c90d249774743d1b273889b1093339ac922d56a968`) | Имена/адреса PC MW, Lua VM guide, SDK-модель типов, coarse-grained render pass'ы | Установленный `speed.exe` статически не привязан к `SPEED_EXE_1_3` из `F:\repos\nfsmw\config\SPEED_EXE_1_3\symbols.json` (файл `orig/SPEED_EXE_1_3/speed.exe` в клоне отсутствует); адреса MW не переносятся на NFSC без сверки PE/ABI. |
| NFS: Underground, GameCube prototype | [Декомпиляция `nfsug`](https://github.com/dbalatoni13/nfsug) | Более ранний срез дерева `Speed`, раннее устройство общих и платформенных слоёв | Один prototype и одна платформа; отличия от финальных игр ожидаемы. |
| NFS Underground 2 | [Реверс-проект `nfsu2-re`](https://github.com/yugecin/nfsu2-re) и его [документация функций/структур](https://yugecin.github.io/nfsu2-re/) | Адреса, типы, символы, формат документации реверса и связи между подсистемами | Это реверс PC-игры, а не исходный проект или доказательство совпадения реализации с Carbon. |
| NFS: Most Wanted, PC retail | [PC reverse-engineering project](https://github.com/s-b-repo/nfsmw-2005-re) | PC-ориентированные адреса, структуры и документация; удобный мост между консольной декомпиляцией и PE x86 | Сообщественный реверс: каждое переносимое наблюдение сверять с целевым NFSC.exe. |
| NFS: Hot Pursuit 2, PS2 | [Windows static-recompilation project](https://github.com/ZloiKILLER/nfshp2-port-win) | Разделение переведённого кода игры, инструментов и нового host/runtime слоя; полезный пример границы между кодом исходной игры и портирующей инфраструктурой | Репозиторий сам описывает себя как PS2 Black Box-версию; это не исходники EA и не свидетельство устройства Carbon. |
| NFS Carbon, Xbox 360 | [Static recompilation project](https://github.com/Sampreeth004/nfs-carbon-recomp) | Организация адресных функций после перевода PowerPC кода в C++, платформенные внешние зависимости | Генерированный C++ представляет машинный код, а не исходное дерево Black Box и не Carbon PC. |
| NFS Carbon, PC | [Небольшой reverse/mod проект](https://github.com/agustinyarrus/nfs-carbon-rebuild) и общий [NFSPluginSDK](https://github.com/berkayylmao/NFSPluginSDK) | Современные следы реверса Carbon PC и восстановленные типы Black Box NFS для MW, Carbon и ProStreet | Ни один из проектов не заявлен как полная декомпиляция Carbon PC или восстановление исходного дерева EA; типы SDK — гипотеза/практическая модель автора. |
| NFS: ProStreet, PC | [Static recompilation project](https://github.com/uvindusl/NFSProStreet_online) | В README описаны x86→C lifting, самостоятельный Win32/D3D9/D3DX HLE runtime и браузерный host; это наглядно показывает, какие слои добавляет порт | Перевод машинного кода в C и собственный runtime не раскрывают архитектуру исходников EA; игровые бинарные файлы в репозитории не поставляются. |
| NFS World | [Официальный каталог EA Open Source](https://gpl.ea.com/nfsworld.html) и локально проверенный пакет EA WebKit 1.26.00 | Реальный middleware tree WebKit/OrigynWebBrowser, JavaScriptCore, WebCore и project/dependency manifests; Win32 debug/opt solution `projects/VS2008/EAWebKit/1.26.00.NFS_World/EAWebKit.sln` | Это браузерный middleware package, не исходники NFS World gameplay/Speed/EAGL. Наличие в solution EAIO, EASTL, EAText, PPMalloc, DirtySock и сторонних библиотек не делает их частью игрового engine tree. |
| ProStreet, Xbox 360 | README MW-декомпиляции упоминает PDB ProStreet как источник пространств имён и видимости | Возможное дополнительное сопоставление имён и ABI между соседними проектами | Сам PDB нужно найти и проверить отдельно; вторичное упоминание не подтверждает его доступность или полноту. |
| NFS: Undercover | [Официальный анонс EA](https://ir.ea.com/press-releases/press-release-details/2008/Need-for-Speed-Undercover-Races-into-Stores/default.aspx) подтверждает разработку Black Box; существуют публичные PC-моды и [их конфигурации](https://github.com/ThirteenAG/WidescreenFixesPack/blob/master/data/NFSUndercover.FusionFix/scripts/NFSUndercover.FusionFix.ini) | Подтвердить принадлежность игры Black Box и наличие практических материалов для PC-версии | Это не публикации исходников/полной архитектуры. Не переносить сюда реверс Wii/PS2: проект порта указывает разработчика Exient ([проект порта](https://github.com/JakX2/nfs-undercover-ps2-to-pc)). |

Carbon PC продолжает проверяться по локальному каноническому PE и текущим REA/Ghidra материалам. Отсутствие исходников в перечисленных репозиториях не доказывает, что никакой закрытый или архивный исходный материал не существует.

Проверка распакованного EA WebKit уточнила границу NFS World: `README-BUILD.txt` описывает WebKit как библиотеку с Win32/Win64/PS3/Xbox 360 целями и требованиями VS 2005/2008; NFS World solution включает WebKit и support libraries. Исходное дерево содержит browser engine и встроенный JavaScript engine, но в просмотренных manifest’ах оно не становится кодом симуляции/рендера игры. Поэтому этот пакет важен как отдельно поставляемый middleware и как пример реального EA build graph, но не как архитектурный шаблон Carbon.

## Что говорит дерево Most Wanted

### Модули

**Наблюдение.** В `configure.py` декомпиляции MW игровая библиотека `Game` перечисляет объектные единицы под `Speed/Indep/SourceLists/`. Среди них есть `zAI`, `zAnim`, `zAttribSys`, `zBWare`, `zCamera`, `zDynamics`, `zEagl4Anim`, `zEcstasy`, `zFEng`, `zGameplay`, `zLua`, `zPhysics`, `zPhysicsBehaviors`, `zPlatform`, `zRender`, `zTrack`, `zWorld` и связанные файлы.

**Ограничение manifest’а.** Этот список нельзя читать как перечень гарантированно собираемых или линкуемых оригинальных объектов. В самом `configure.py` есть флаг `NonMatching` с комментарием, что такие объекты не совпали и не должны линковаться; ряд записей помечен именно так. Значит, manifest подтверждает каталог целей и единиц, которыми оперирует matching-проект, но не оригинальные границы единиц EA и не готовность каждого тела. См. комментарий и правила объектов в [configure.py](https://github.com/dbalatoni13/nfsmw/blob/main/configure.py#L3512-L3520), а список Game — [ниже по файлу](https://github.com/dbalatoni13/nfsmw/blob/main/configure.py#L3550-L3610).

**Вывод.** Проект выглядит как большое приложение `Speed` с отдельными игровыми подсистемами и общей кодовой базой, а не как единая монолитная реализация с названием `EAGL`. `EAGL4Anim` по этому manifest — один из объектных модулей рядом с физикой, миром, интерфейсом, рендером и звуком. В manifest также присутствуют отдельные группы/библиотеки `rcmp` и `snd`.

Эти имена — удобные ориентиры для поиска аналогов в Carbon. Их нельзя автоматически принимать за имена исходных файлов, библиотек или классов NFSC PC: часть дерева и grouping восстановлены в проекте декомпиляции.

**Сравнение с Underground.** У поддерживаемого `nfsug` GameCube prototype структура отличается: manifest использует `Speed/Indep/Src/EAGL4Anim/` с отдельными файлами `Skeleton.cpp`, `System.cpp`, `AnimBank.cpp` и др.; рядом перечислены `World`, `FEng`, `EAXSound`, streaming/replay единицы. README ограничивает поддержку prototype `GNDP8P` (10 сентября 2003) и предупреждает, что assets/assembly не включены ([репозиторий и README](https://github.com/dbalatoni13/nfsug), [manifest EAGL4Anim](https://github.com/dbalatoni13/nfsug/blob/main/configure.py#L3423-L3446)). Это усиливает вывод, что названия и точная раскладка менялись между играми/платформами; одинаковый каталог не доказывает одинаковый контракт.

### Платформенные слои и сборка

**Наблюдение.** Конфигурация MW содержит отдельные ветви целей Win32, GameCube/Wii, PS2 и Xbox 360, платформенные параметры компилятора/линкера, include-пути, макросы и выбор соответствующих object-файлов.

**Вывод.** Общий код, вероятно, собирался с платформенными адаптерами и условной компиляцией; один и тот же подсистемный контракт мог иметь разные реализации ввода, рендера, памяти, потоков, звука и системного старта. Кросс-платформенный каталог `Indep` в decomp-проекте нужно сравнивать с платформенными деревьями, а не считать свидетельством идентичного исходника на всех консолях и PC.

**Ограничение.** `configure.py` — конфигурация проекта matching-декомпиляции. Она даёт хорошие следы object-разбиения и toolchain целей, но не является подтверждённым оригинальным build-скриптом EA. Точные версии компилятора, linker response files, precompiled headers, generated headers, порядок линковки и границы библиотек Carbon PC нужно устанавливать отдельно.

### Языки и данные

- **C++:** основное множество видимых игровых единиц в `SourceLists` имеет расширение `.cpp`; это сильный признак C++-центрального игрового кода в исследуемом поколении, но не доказательство, что весь Carbon был только C++.
- **C:** manifest перечисляет C-файлы в поставляемых библиотеках, например в аудио/системном коде. Значит, по крайней мере часть зависимостей и низкоуровневых компонентов могла быть написана на C.
- **Lua:** в MW manifest есть `zLua.cpp`, а конфигурация содержит `LUA_NUMBER=float`; это доказывает compile-time интеграцию Lua-related кода в данном matching-проекте, но само по себе ничего не говорит о Carbon. Утверждения о версии расходятся: [NFS-MW-Lua-Toolkit](https://github.com/VAX325/NFS-MW-Lua-Toolkit) называет модифицированный Lua 5.0.1 с четырёхбайтовым `lua_Number`, а [гайд PC MW reverse](https://github.com/s-b-repo/nfsmw-2005-re/blob/main/docs/SCRIPT_VM_GUIDE.md) заявляет Lua 5.0.2 с изменённой раскладкой opcode и описывает извлечение bytecode из bundles. Эти заявления основаны на разных инструментах и доказательствах; считать их разрешёнными одним manifest’ом нельзя. В NFSU GameCube manifest нет `zLua`/`LUA_NUMBER`. В Carbon PC Ghidra подтвердила Lua-related API strings и `LuaCall` dispatch; неизвестны точная версия/ABI, формат и размещение игровых скриптов.
- **Шейдеры и игровые данные:** исходники/байткод эффектов, chunk-ресурсы, таблицы атрибутов и конфигурационные данные образуют самостоятельный контентный поток. Они не обязаны быть единицами C++ компиляции. Текущие наблюдения по FX см. в [SHADERS.md](SHADERS.md).
- **Assembly:** в просмотренных материалах не найдено достаточного основания утверждать, что отдельные исходные ASM-модули были частью Carbon PC. Проверить inline assembly, ассемблерные object-файлы и платформенные оптимизированные библиотеки по manifest’ам и адресам импортов; до такой проверки оставлять вопрос открытым.

## Рабочая гипотеза о precompile-структуре

Следующая схема — **гипотеза для проверки**, составленная по MW/UG следам. Она не утверждает точное исходное дерево Carbon:

```text
Speed (игровое приложение)
├─ общая основа: bWare, память, контейнеры, потоки, время, файловый ввод
├─ данные/инструменты исполнения: AttribSys, VLT/chunks, Lua-интеграция
├─ симуляция: gameplay, physics, physics behaviors, dynamics, AI, track/world
├─ подача сцены: culling/streaming, renderer/Ecstasy, эффекты и shaders
├─ frontend: FEng, интерфейсы, меню, input и коммуникации
├─ сервисы: EAXSound, speech, compression/RCMP и прочие библиотеки
├─ EAGL4Anim: анимационная подсистема, включённая рядом с остальными модулями
└─ платформенная реализация: PC/Win32, PS2, GameCube, Xbox 360 и их SDK/runtime
```

Возможный выпускной граф: исходные единицы подсистем → объектные файлы → статические/внутренние библиотеки → game executable; отдельно компилируются эффекты/шейдеры и упаковываются data chunks. Это соответствует наблюдаемым object lists, платформенным конфигурациям и внешним ресурсам, но сам граф линковки Carbon PC ещё не подтверждён.

### Промежуточный итог

Доступные материалы поддерживают гипотезу о платформенно-настраиваемом игровом проекте с отдельными зонами симуляции, мира, рендера, интерфейса, звука и анимации; рядом существовали скриптовые и ресурсные форматы, но их состав отличался по игре и платформе. Они **не** дают одной восстановленной структуры исходников Carbon PC. Наиболее полезная модель для дальнейшей проверки — не «найти правильное название EAGL», а сопоставить каждый видимый NFSC модуль с адресами/ABI/данными и отдельно реконструировать сборочные границы по PE и прямым артефактам.

## Термины и доказательность имени движка

Публичные материалы уверенно показывают дерево `Speed`, класс/единицу `SpeedScript` в MW и файлы/единицы `EAGL4Anim`. Они не устанавливают, что EA называла всю игровую платформу `EAGL`, что EAGL было отдельным middleware-продуктом либо что EAGL ограничивался анимацией. Такие широкие трактовки встречаются в сообществах и реверс-проектах, но относятся к интерпретациям, а не к первичному build-документу Black Box. Для NFSC PC следует фиксировать только обнаруженные имена, ABI и связи из конкретного PE, а общее имя движка оставлять открытым.

Статическая рекомпиляция Carbon Xbox 360 и PS2 Hot Pursuit 2 полезна, чтобы видеть результат перевода машинного кода и необходимую host-инфраструктуру. Это материалы о восстановлении/переносе поведения, не о первоначальном исходном дереве до компиляции. Аналогично, [NFSPluginSDK](https://github.com/berkayylmao/NFSPluginSDK) описывает себя как попытку восстановить скомпилированные типы для нескольких Black Box NFS; его заголовки могут быть сравнительными подсказками, но не являются доказательством оригинальных типов, ownership или module boundaries без независимой сверки.

## Прямые наблюдения в NFSC PC

Целевой PE открыт в REA/Ghidra 12.2, x86, image base `0x00400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`. Адреса ниже — VA. Результаты относятся именно к этому файлу; Ghidra pseudocode — её представление инструкций, не исходный текст. Полный локальный evidence bundle находится в игнорируемом `rea-temp/engine-source-architecture-evidence.json` и не нужен для чтения этого документа.

| Наблюдение | Адреса и подтверждение | Что позволяет утверждать | Чего не доказывает |
|---|---|---|---|
| EAGL4 animation loader | Строка `EAGL4::DynamicLoader CAnimBank` по `0x009C5D20`, ссылка из `0x0045240C`; код вызывает `0x0044E8E0(label, arg1, arg2)` при настройке объекта и затем работает с `AnimationBank`. | В Carbon PE есть прямой кодовый путь с EAGL4/CAnimBank label, связанный с animation-bank setup. | Официальное имя всего движка или то, что EAGL — один самостоятельный middleware package. |
| EAGL4 animation memory pool | `EAGL4Anim Memory Pool` по `0x009CA684`, ссылка из `0x004F01D4`; Ghidra on-the-fly pseudocode от `0x004F01D0` передаёт строку через указатель на функцию. | Название пула участвует в кодовом пути Carbon, а `EAGL4Anim` — не только чужая подпись в MW manifest. | Тип/назначение callee, время жизни пула, точное layout и все зависимости animation system. |
| Lua dispatch labels | `LuaCall:raceover` и соседние `LuaCall:*` строки по `0x009D9218..0x009D92A8`; xref на `0x009D9218` идёт в `0x0064AE20`. Условные ветви состояния выбирают labels и вызывают `0x0050C370`. | Статический кодовый путь Carbon связывает игровые состояния с именованными LuaCall labels; Lua integration подтверждается значительно сильнее, чем одним MW manifest’ом. | Содержимое/формат конкретных скриптов, их bundle location, полный runtime ABI и версию Lua; статический путь не доказывает исполнение в конкретном игровом сценарии. |
| Lua API/error path | Ошибка `value for 'lua_getinfo' is not a function` по `0x009D9C60`, xref `0x00661444`; контекст `0x00661420` проверяет аргумент и вызывает error helper. Также присутствуют `lua_size_t`, `LuaDebug`, `LuaAttributes` и связанные строки. | В Carbon PE присутствуют API-подобные имена/проверки, совместимые с встроенной Lua интеграцией. | Совпадение Carbon VM с чистой Lua конкретной версии: такие строки не устанавливают точный opcode ABI. |
| Встроенный source path | `f:\generate-pc\carbon\branches\leadplat\speed\indep\src\feng\FEPackage.cpp` по `0x009D74D8`, xref `0x005ECDCE`; код `0x005ECD40` передаёт строку helper’у вместе с `0x3AF`. | Бинарник сохранил Carbon PC source-tree path для `Speed/Indep/Src/FEng/FEPackage.cpp` и строка используется кодом. Это сильный след внутреннего имени дерева `Speed` и подсистемы FEng в Carbon PC. | Полное исходное дерево, build target name или расположение всех source units. |
| Другие EAGL strings | В Ghidra string inventory есть `EAGL_TOOLLIB_VERSION` (`0x009C9D84`), `EAGL4Anim::BankStat::mBankFileName` (`0x009C9E83`), dynamic-symbol и destructor-list labels, плюс `print_ch_eaglrend`, `print_ch_eaglanim`, `print_ch_eaglcore`. | Набор subsystem/tooling/diagnostic labels связан с рендером, анимацией и core на уровне именования бинарника. | Разделение их в оригинальных DLL/static libs. Для `EAGL_TOOLLIB_VERSION` Ghidra не показала xref, что не равносильно доказательству отсутствия использования. |

Эти наблюдения поддерживают уточнённый вывод: Carbon PC действительно содержит `Speed` source-path evidence и EAGL4Anim/Lua интеграции. Они делают версию «EAGL4Anim — отдельная анимационная система внутри более крупного Speed проекта» правдоподобной, но пока не доказывают всю структуру исходных библиотек. Для Lua в частности фиксируется наличие интеграции и dispatch, а не точная редакция/ABI или полнота script content.

Отдельный полный проход печатных строк PE также нашёл `..\\..\\World\\Global\\Scripts\\PrecullerBooBooScript.hoo` (file offset `0x5EE844`) и provenance ресурса `C:\\Speed\\World\\Global\\Art\\NIS\\IntroNisBL12\\IntroNisBL12.max` (file offset `0x5F02B0`) рядом с записью инструмента `EA3Translator.dle - 6.182 ... [EA3 3.26.6]` (`0x5F0338`). Это следы именованных игровых данных и asset pipeline, но суффикс `.hoo` и путь `.max` сами по себе не устанавливают исполняемость скрипта или исходные границы кода.

## Как переносить выводы в Hyperlinked

1. Привязывать каждую кандидатную подсистему к конкретным строкам, импортам, xrefs, vtables, адресам и объектам в NFSC.exe; не переносить имя только из MW/UG.
2. Сравнивать отдельно платформу и поколение: PC MW x86 полезнее для Carbon PC, чем GameCube/PS2/Xbox 360, но даже близкий PC build может отличаться.
3. Утверждать структуру класса/модуля только при нескольких согласующихся признаках: адресные функции, layout/ABI, callers/callees и данные. Различия описывать как варианты, а не сливать в единую версию.
4. Публичный код читать как внешний исследовательский материал: в Hyperlinked сохранять ссылки, собственное описание и проверенные факты, не копировать большие фрагменты чужой реализации.
5. Разделять «восстановить поведение NFSC.exe» и «сделать новую архитектуру для x64/Remix». Последнее не доказывает, как выглядел оригинальный проект до компиляции.

## Проверка по локальным клонам MW (январь 2027)

Материалы ниже — **наблюдения по MW** и отдельно **наблюдения по каноническому NFSC.exe** (`O:\Need_for_Speed_-_Carbon\NFSC.exe`, PE x86, base `0x400000`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`). Смешивать адреса, имена и layout этих бинарников запрещено. Установленный `O:\NFS MW\speed.exe` (`325304a2…`) используется только как факт наличие PC-копии; его соответствие конфигурации `SPEED_EXE_1_3` (`F:\repos\nfsmw\config\SPEED_EXE_1_3\symbols.json`, `meta.image_base=0x400000`, `segments[0] .text 0x401000..0x890000`) статически не подтверждено.

| Вопрос | Наблюдение (MW) | Оценка для NFSC / Hyperlinked |
|---|---|---|
| №2, №9: объектные единицы `Game` и границы `zRender` | В `F:\repos\nfsmw\configure.py:33-39,159-173` PC-цель — `SPEED_EXE_1_3` (`Platform.WIN32`, `Win32/7.1`, `/MACHINE:X86`). Флаг `NonMatching = False  # Object does not match and should not be linked` в `configure.py:759-765`; все 34 SourceList-единицы `Game` в `configure.py:780-849` помечены `Object(NonMatching, ...)`. `src/Speed/Indep/SourceLists/zRender.cpp:1-4` в этом снимке содержит только pragma и не включает `.cpp`. | **Наблюдение MW:** PC manifest не даёт ни одной `Matching`-единицы `Game` и не доказывает существование отдельного `zRender`-модуля в исходниках EA. Границы `hyperlib/renderer/*` и `hyperlib/world/*` должны подтверждаться адресами/ABI NFSC.exe, а не именами SourceList. |
| Где в MW лежат streaming / parameter map / visible sections | `zEcstasy.cpp:8-36` включает `Ecstasy/eStreamingPack.cpp`; `zWorld.cpp:56` включает `World/ParameterMaps.cpp`; `zTrack.cpp:18,22` включает `TrackStreamer.cpp` и `VisibleSection.cpp`; `zAttribSys.cpp:8-22` — только `AttribSys/Runtime/Common/*`. Прямого `Fog*.cpp` в списках `zRender/zEcstasy/zWorld` нет (`Speed/Indep/Src/Ecstasy/EcstasyEx.hpp:8` упоминает `eInitHorizonFogDisplayList`; не путать с `Speed/GameCube/Src/Ecstasy/EcstasyEx.hpp:8`). | **Гипотеза по роли:** совпадение доменов (`ParameterMaps`, `TrackStreamer`, `eStreamingPack`) с `hyperlib/streamer/*` не доказывает ту же раскладку в Carbon; `parameter_map` в NFSC — прямое наблюдение по `0x00A7AB58`/`0x007D1F50`, а не заимствование из MW. Отдельный fog-модуль `fog_renderer.*` в Hyperlinked тоже подтверждён NFSC-адресами, а не MW-структурой. |
| №8: общие символы PC MW ↔ NFSC | `F:\repos\nfsmw-2005-re\docs\renames.csv:1006,1018,1033` даёт coarse-grained имена `RenderWorldShadowMapOrLighting @0x6D0B00`, `RenderWorldGeometryAndEffects @0x6DE300`, `D3D9_PerFrame_RenderAndPresent @0x6E7220`; `docs\SCRIPT_VM_GUIDE.md:47-49,66,440-451,632-651` описывает Lua 5.0.2-like VM (`POS_A=24`, 4-byte `lua_Number`, JDLZ-обёрнутые `.luac` в `gameplay.bun`); `docs\nfsplugin_sdk_mw05\MW05.h:43` — `PrecullerMode @0x8FAE44`; `docs\...\timeofdaylightinglayout.h:31-58` — поля `FogHazeColour`/`FogSkyColour`/`FogDistanceScale`. Поиск `parameter_map` в `speed_renames.txt` дал 0 совпадений; `sdk_addrs.json` в клоне `nfsmw-2005-re` отсутствует (в `F:\repos\nfsmw\config\SPEED_EXE_1_3\symbols.json` этот поиск не проводился). | **Наблюдение MW / вывод для NFSC:** совпадения только на уровне ролей (shadow/world render pass, Lua dispatch, time-of-day fog, preculler), не адресные. Не переносить `0x6D0B00`, `POS_A`, `0x8FAE44`, имена полей или Lua bundle-формат в разделы NFSC без прямой сверки по каноническому PE. В Hyperlinked Lua пока зафиксирован только как `LuaCall:*`/API-строки и dispatch (`0x0064AE20` по документации), без VM-реконструкции. |
| №6/№7: Lua и границы EAGL4Anim/Speed/renderer | MW-документация даёт `ExecuteLuaVMOpcodes @0x60E9D0`, `CallLuaScriptFunctionD @0x6126A0`, `RegisterScriptNativesGameplay @0x61E750` и coroutine-путь; `nfsmw` manifest использует `Speed/Indep/SourceLists/` и `EAGL4Anim`. | **Не доказано для Carbon:** наличие Lua-интеграции и EAGL4Anim-строк в NFSC.exe зафиксировано выше напрямую; версия/ABI Lua, bundle location и границы между `EAGL4Anim`, `Speed` и renderer в NFSC остаются открытыми. |
| FCW для x87-цепочки Fog (`0x007C8130`/`0x007C8040`/`0x007C7F90`) | — | **Прямое NFSC-наблюдение (Frida spawn канонического `NFSC.exe`, PID отдельный, игра с модами не затрагивалась):** на входе процесса `_controlfp(0,0) = 0x9001f` → биты PC `0x10000` = 24-bit. Это совпадает со статическим CRT-выводом (`entry 0x87E926` → `0x87F1A6` → `_controlfp(0x10000,0x30000)`). Записей в `[0x00B74D64]`/`A72C*` за короткий старт не зафиксировано (PAGE_GUARD не поставился, `VirtualProtect` вернул false; исключение завершило spawn-процесс). PC/RC в самих точках вызова x87-цепочки и writers override-блока по-прежнему не доказаны; нативный путь сохранён. |

Дополнительная проверка по каноническому PE: адреса `0x007D1F50`, `0x0064AE20` и `0x00729320` подтверждены в локальных REA-материалах Hyperlinked; подтверждения по сторонней копии `F:\Need for Speed - Carbon\NFSC.exe` (SHA-256 `baaaaec3…`) **не** принимаются как доказательства для канонического образа.

## Открытые вопросы

- Как разработчики называли весь runtime/engine внутри Black Box: `Speed`, `Speed Pipeline`, EAGL или несколько отдельных технологий?
- Какие модули и toolchain конфигурации MW сохранились в Carbon PC, а какие заменены или переорганизованы?
- Есть ли у NFSC PC доступные PDB/map/object manifest либо сведения о compilation units, позволяющие восстановить исходные границы файлов?
- Какие C/C++/ASM модули были собственными, а какие пришли из SDK и middleware?
- Какие конкретные Lua bundles и bytecode/ABI version потребляет Carbon `LuaCall` path, и при каких состояниях он вызывается в игре?
- Где проходят фактические binary/library границы между `EAGL4Anim`, игровым `Speed` кодом и renderer/scene systems в Carbon?
- Какие общие классы/структуры совпадают между NFSMW PC и NFSC PC после проверки адресов и ABI?
- Какие `Game` object entries в MW manifest являются matching, а какие `NonMatching`; есть ли аналогичная надёжная разбивка для PC Carbon?
- Какие описания Lua 5.0.1/5.0.2 относятся к конкретным платформам и версиям MW, и есть ли прямой след такого VM в Carbon PC?
- Есть ли у доступных ProStreet/Undercover/HP2 материалов именно build metadata или исходные compilation manifests, а не только recompilation/mod infrastructure?
