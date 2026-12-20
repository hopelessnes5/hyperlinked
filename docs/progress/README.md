# Карты и история реконструкции

[Открыть локальный каталог](preview/index.html) · [Карта Hyperlinked](../progress.svg)

Для просмотра на диске откройте `preview/index.html` в браузере. Страницы работают без сервера. На GitHub SVG открывается отдельно, а HTML нужно скачать вместе с соседними файлами или опубликовать на статическом сайте.

| Проект | Запись | Числитель | История |
|---|---|---|---|
| Hyperlinked | Адрес EXE | Прослеженный переход к C++ (`cplusplus`) | [HTML](preview/hyperlinked/history.html) · [JSON](preview/hyperlinked/history.json) |
| OpenPrototype | Адрес или диапазон как одна запись | Модель C++ (`model`). Покрытие другой моделью (`covered`) считается отдельно | [HTML](preview/openprototype/history.html) · [JSON](preview/openprototype/history.json) |
| Battlefield Vietnam | Стабильный идентификатор клиента | `implemented` и `behavior_verified` по одному разу | [HTML](preview/bfv/history.html) · [JSON](preview/bfv/history.json) |

Знаменатель равен числу записей выбранного реестра. Доля не измеряет готовность игры. Увеличение реестра может снизить долю при росте абсолютного числителя.

Во всех проектах одна запись занимает квадрат 28 × 28 в системе координат SVG шириной 1000. Для каждой подсистемы генератор выделяет целые клетки и делит их между модулями. Свободное место в конце ряда остаётся пустым. Чтобы увидеть полное название модуля, адрес или идентификатор, статус и источник, откройте SVG отдельно в браузере и наведите указатель на клетку.

Карта читает рабочий файл. История выбирает по цепочке первых родителей последний коммит каждого дня UTC по времени коммитера и читает реестр именно этого коммита. Дни без реестра пропускаются. Для полного ряда нужна полная локальная история Git. При изменении реестра после коммита показатели на карте и в последней точке могут расходиться.

## Обновление из корня Hyperlinked

Python 3.10+ и Git. Первая команда обновляет основную карту. Остальные обновляют соответствующую секцию каталога и его индекс. Пути к соседним репозиториям указаны для текущей рабочей станции.

```powershell
rtk python -B tools/progress_map.py
rtk python -B tools/progress_portal.py --project hyperlinked --repo . --output docs/progress/preview
rtk python -B tools/progress_portal.py --project openprototype --repo F:/repos/OpenPrototype --output docs/progress/preview
rtk python -B tools/progress_portal.py --project bfv --repo 'O:/BfVietnam reversed' --output docs/progress/preview
```

Для отдельной карты используйте `tools/progress_map.py --project <профиль> --input <реестр.json> --output <карта.svg>`. Внешний профиль не может заменить штатную карту Hyperlinked. Для истории с иной вершиной Git предусмотрены `tools/progress_history_shared.py --project <профиль> --repo <репозиторий> --ref <ревизия> --output <история.json>` и `tools/progress_history_page.py --input <история.json> --output <история.html>`.

## Формат обмена

В каталоге проекта находятся `map.svg`, `history.html` и `history.json`. Версия 1 хранит `project`, `metric`, `registry`, `sampling`, `done_states` и массив `points` по возрастанию дат. Для каждой точки заданы `date`, `commit`, `total`, `done` и `counts` по исходным статусам. Процент и разница с предыдущей точкой вычисляются при отображении. Дополнительное поле `map_snapshot` содержит числитель и знаменатель рабочей карты на момент экспорта.

Пять опубликованных точек OpenPrototype перенесены из `tools/progress_history.py` этого проекта в отдельный раздел `archive` с метрикой `legacy_evidence_intersection`. Старая методика сопоставляла evidence коммита с более поздним реестром. Архив не участвует в графике и приросте.

## Перенос без замены локальных генераторов

1. В соседнем проекте разместите в `tools/` файлы `progress_history_shared.py`, `progress_history_page.py`, `progress_portal.py` из [tools](../../tools/). Копию `progress_map.py` назовите `progress_map_shared.py`, чтобы сохранить исходный генератор проекта. Для прямого запуска копии задайте `LOCAL_PROJECT` по проекту и укажите отдельный `--output`. Копия защищает штатные SVG от перезаписи.
2. Для OpenPrototype перенесите [openprototype.py](../../tools/progress_transfer/openprototype.py) в `tools/export_openprototype.py`. Для BF Vietnam перенесите [bfv.py](../../tools/progress_transfer/bfv.py) в `tools/export_bfv.py`. Запускайте соответствующий файл через Python. Он создаёт отдельный `docs/progress-export/`. Для BF Vietnam сохраняются прежние `docs/status/progress.svg`, журнал событий и карта функций. Для OpenPrototype сохраняются прежние `docs/history.*`.
3. Для сайта готовый каталог `preview/` можно целиком разместить под именем `progress/`, включая файл `progress-portal-v1.txt`. [Патч ссылок](../../tools/progress_transfer/site.patch) добавляет переходы из карточек Hyperlinked и OpenPrototype в `projects.json`. В карточке OpenPrototype ссылка «История прогресса» сохраняет старый адрес, а «Общая история проекта» открывает новую страницу. У BF Vietnam в текущем каталоге нет своей карточки. Его история доступна из общего индекса.
4. Для импорта на сайте достаточно трёх модулей истории и каталога из шага 1. Параметр `--import-dir` указывает на папку с парой JSON и SVG. Для чтения проекта напрямую через `--repo` нужен также `progress_map_shared.py`. В локальную копию сайта перенесены все четыре модуля.

```powershell
rtk python -B tools/progress_portal.py --project openprototype --import-dir F:/repos/OpenPrototype/docs/progress-export/openprototype --output progress
```

При первом экспорте укажите новый подкаталог. Портал сам создаст в нём маркер `progress-portal-v1.txt`. Повторная запись разрешена только в каталог с этим маркером. Если путь уже занят другой папкой, выберите новый путь. Для обновлений переносите весь каталог вместе с маркером.

До записи портал проверяет данные и формирует индекс с учётом соседних проектов. Он отклоняет пустую историю и импорт OpenPrototype без точного совпадения всех пяти опубликованных архивных точек. Файлы подготавливаются во временных файлах и заменяются по одному. Сбой файловой системы на этапе замены может потребовать повторного экспорта.

Сайт импортирует готовый SVG без очистки содержимого. Используйте экспорты из доверенных репозиториев. В локальном каталоге сайта ссылки добавлены в шаблон главной страницы, карточки и готовые HTML. Для последующих обновлений `progress/` запускать сборщик сайта не требуется.
