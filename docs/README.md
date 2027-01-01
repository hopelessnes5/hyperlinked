# Документация Hyperlinked

Описание реконструкции Need for Speed: Carbon: исследовательские заметки и карта кодовой базы. Все страницы составлены по текущим исходникам и, где указано, по статическому анализу оригинального `NFSC.exe`.

## Прогресс

[История Hyperlinked](https://hopelessnes5.github.io/progress/hyperlinked/history.html) · [Карты и история трёх проектов](https://hopelessnes5.github.io/progress/) · [Карта](coverage/map.svg) · [Реестр функций](progress/functions.json) · [Правила подсчёта](../tools/coverage/reconstruction.py)

## Исследования

- [Очередь реконструкции](RECONSTRUCTION_QUEUE.md) — текущие открытые направления и их следующий шаг.
- [Handoff по реконструкции рендера](RENDER_RECONSTRUCTION_HANDOFF.md) — текущая точка продолжения shadow-map culling и следующий renderer data flow.
- [Инструментарий реверса и конечная цель](REVERSE_ENGINEERING_TOOLCHAIN.md) — статический стек, инструменты будущего динамического этапа и двухэтапная цель реконструкции.

- [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md) — данные рендера, камер, видов и освещения, точки наблюдения и ограничения.
- [SHADERS.md](SHADERS.md) — хранение, загрузка и привязка шейдеров; таблица `shader_lib`, техники, параметры. Декомпилированные HLSL лежат в [shaders/README.md](../shaders/README.md).
- [REMIX_CAMERA.md](REMIX_CAMERA.md) — исследование передачи камеры в RTX Remix: путь матриц в D3D9, условие записи в `eEffect::SetTransforms`, профили FX и неподтверждённые причины проблем с камерой.
- [REMIX_PLUS.md](REMIX_PLUS.md) — путь ресурсов Carbon через x86 Bridge в RT-сцену Plus, ограничения камеры и границы кадра.
- [REMIX_PLUS_HANDOFF.md](REMIX_PLUS_HANDOFF.md) — продолжение интеграции, открытые вопросы и критерии первого кадра.
- [ENGINE_MODERNIZATION.md](ENGINE_MODERNIZATION.md) — ревизия движка, риски в C++ и план модернизации стриминга, памяти и рендера.
- [ENGINE_SOURCE_ARCHITECTURE.md](ENGINE_SOURCE_ARCHITECTURE.md) — публичные NFS декомпиляции и реверсы, возможное устройство исходного дерева Black Box до компиляции и ограничения переноса на Carbon PC.

## Карта кодовой базы

- [HYPERLIB_CORE.md](HYPERLIB_CORE.md) — базовые утилиты, математика, хеши, хуки, коллекции (`src/hyperlib`, `src/hyperlib/collections`).
- [HYPERLIB_MEMORY_STREAMER.md](HYPERLIB_MEMORY_STREAMER.md) — аллокаторы, пулы памяти и стример (`src/hyperlib/memory`, `src/hyperlib/streamer`).
- [HYPERLIB_ASSETS.md](HYPERLIB_ASSETS.md) — загрузчики и структуры ассетов: геометрия, текстуры, свет, эффекты, трасса (`src/hyperlib/assets`).
- [HYPERLIB_WORLD.md](HYPERLIB_WORLD.md) — мир, физика, коллизии, сетка, машины и attrib-хранилище (`src/hyperlib/world`, `src/hyperlib/cars`, `src/hyperlib/vault`).
- [HYPERLIB_RENDERER_CORE.md](HYPERLIB_RENDERER_CORE.md) — ядро рендера от `anim_scene` до `light_renderer` (`src/hyperlib/renderer`).
- [HYPERLIB_RENDERER_SCENE.md](HYPERLIB_RENDERER_SCENE.md) — сцена, таргеты, вид, время суток и per-view проходы (`src/hyperlib/renderer`, `src/hyperlib/renderer/per_view`).
- [HYPERLIB_GAMEPLAY_UI_UTILS.md](HYPERLIB_GAMEPLAY_UI_UTILS.md) — игровой поток, GPS, гонки, UI, Trolli и утилиты (`src/hyperlib/gameplay`, `src/hyperlib/online`, `src/hyperlib/ui`, `src/hyperlib/utils`).
- [HYPERLINKED_PATCHES.md](HYPERLINKED_PATCHES.md) — слой патчей и перехватов, точка входа DLL и консоль (`src/hyperlinked`, `src/hyperconsole`).

## Соглашения

- [RECONSTRUCTION_WORKFLOW.md](RECONSTRUCTION_WORKFLOW.md) — практический порядок реконструкции: границы работы, evidence → контракт → код → логическая сверка, документация и честный статус проверки.
- Адреса абсолютные для 32-битного процесса и относятся к исследованному `NFSC.exe` (SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`).
- Наблюдения, выводы и неизвестное различаются явно; неразрешённые места не выдаются за подтверждённые.
- Сборка и игровые проверки в этих документах не выполнялись, если не указано иное.
