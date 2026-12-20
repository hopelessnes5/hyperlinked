# Hyperlinked

Реконструкция подсистем **Need for Speed: Carbon** на C++ для Windows x86. Библиотека [hyperlib](src/hyperlib) описывает структуры игры и реализует часть её функций. Плагин [hyperlinked.asi](src/hyperlinked) подключает эти реализации к оригинальному `NFSC.exe`.

[Документация](docs/README.md) · [Камера и свет](docs/RENDER_CAMERA_LIGHTS.md) · [Шейдеры](docs/SHADERS.md) · [RTX Remix](docs/REMIX_CAMERA.md) · [Лицензия BSD-3-Clause](LICENSE)

## Прогресс реконструкции

[![Карта по группам функций](docs/coverage/map.svg)](docs/coverage/map.svg)

[История по дням](https://hopelessnes5.github.io/progress/hyperlinked/history.html) · [Данные JSON](docs/coverage/history.json) · [Правила подсчёта](tools/coverage/measure.py) · [Все проекты](https://hopelessnes5.github.io/progress/)

Зелёным отмечены адреса с переходом `hook::jump` в подключённых группах патчей. В знаменатель входят уникальные адреса переходов и прямых вызовов `call_function` и `call_method`, записанные числами в исходниках. Учитывается статическая связь с `patches::init`. Поведение при запуске требует отдельной проверки.

Одна ячейка соответствует одной записи в своей группе. Процент относится только к найденным записям. Карта показывает рабочую копию, история — последний коммит каждого дня UTC по цепочке первых родителей Git. Коммиты, меняющие только `docs/coverage/`, пропускаются.

После изменения исходных данных и после коммита выполните `rtk python -B tools/coverage/dashboard.py` из корня проекта. Для локального просмотра откройте `docs/coverage/history.html`. Параметр `--check` проверяет актуальность файлов без перезаписи. Нужны Python 3.10+ и полная история Git.

<details>
<summary>Обзор подсистем и исследований</summary>

| Категория | Пример в репозитории |
| --- | --- |
| **Тип** | Объявлен класс или описаны поля, как у [загрузчика машин](src/hyperlib/cars/car_loader.hpp). |
| **C++** | Восстановлена часть логики, например [расчёт смещения текстуры](src/hyperlib/assets/textures.cpp#L157). |
| **EXE** | Код вызывает функцию по адресу в игре, например [запрашивает высоту в точке](src/hyperlib/world/collision.cpp#L8). |
| **Анализ** | Опубликованы результаты исследования, например [декомпилированные HLSL-файлы](shaders/README.md). |
| **Вопрос** | Вывод требует проверки. Например, пока не установлена [причина проблем с камерой в RTX Remix](docs/REMIX_CAMERA.md). |

[Отрисовку машин](src/hyperlib/renderer/vehicle_render_conn.cpp#L46) выполняет игра. [Обновление автомобильных огней](src/hyperlib/renderer/vehicle_render_conn.cpp#L56) для одного или двух профилей реализовано на C++. Если профилей больше двух, код передаёт управление игре.

</details>

## Навигация по коду

| Раздел | Что разобрано |
| --- | --- |
| [Ядро рендера](docs/HYPERLIB_RENDERER_CORE.md) · [Сцена](docs/HYPERLIB_RENDERER_SCENE.md) | Отсечение объектов, очередь моделей, проходы основного вида, зеркала и отражений |
| [Камера и освещение](docs/RENDER_CAMERA_LIGHTS.md) | Матрицы видов, источники света, фары и время жизни данных кадра |
| [Эффекты D3DX9](docs/SHADERS.md) · [Шейдеры HLSL](shaders/README.md) | Загрузка эффектов, техники и [30 декомпилированных файлов FX](shaders/nfsc) |
| [Камера в RTX Remix](docs/REMIX_CAMERA.md) | Условия передачи матриц камеры через `SetTransform` |
| [Ядро hyperlib](docs/HYPERLIB_CORE.md) · [Память и стриминг](docs/HYPERLIB_MEMORY_STREAMER.md) | Математика, коллекции, пулы памяти и загрузка секций трассы |
| [Ресурсы](docs/HYPERLIB_ASSETS.md) · [Мир](docs/HYPERLIB_WORLD.md) | Модели, текстуры, коллизии, данные машин и атрибуты Vault |
| [Игровые системы и UI](docs/HYPERLIB_GAMEPLAY_UI_UTILS.md) | Состояния гонки, GPS, HUD, Trolli и служебные функции |
| [Плагин и консоль](docs/HYPERLINKED_PATCHES.md) | Точка входа, подключение патчей и отдельная утилита [hyperconsole](src/hyperconsole) |

## Совместимость

Код использует абсолютные адреса 32-битного процесса. При загрузке [плагин проверяет относительный адрес точки входа](src/hyperlinked/dllmain.cpp), но совпадение одного адреса не гарантирует совместимость остальных. В [документации](docs/README.md) указан SHA-256 исследованного `NFSC.exe`.

Для проверки сборки, поведения в игре и работы камеры в RTX Remix нужны отдельные испытания.
