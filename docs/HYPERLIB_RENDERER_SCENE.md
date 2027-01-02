# Рендерер сцены hyperlib: от model_renderer до world_renderer

## Назначение

Документ описывает подсистему рендера сцены в `src/hyperlib/renderer`: модули от [model_renderer.hpp](../src/hyperlib/renderer/model_renderer.hpp) до [world_renderer.hpp](../src/hyperlib/renderer/world_renderer.hpp) и все файлы каталога [per_view](../src/hyperlib/renderer/per_view). Это обзор по исходникам Hyperlinked для Need for Speed: Carbon: какие сущности определены, какие контракты и инварианты видны в коде, какие данные привязаны к адресам игры и что в проекте реализовано на C++ заново. Общая карта видов, камер и освещения находится в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md); здесь она не повторяется полностью, а используется как контекст.

Документ не устанавливает поддержку публичного API, потокобезопасность или поведение в игре. Там, где исходники не дают ответа, явно указано **unknown**.

## Карта файлов

| Файл | Роль | Ключевые типы/функции |
|---|---|---|
| [model_renderer.hpp](../src/hyperlib/renderer/model_renderer.hpp) | Интерфейс отрисовки моделей для вида | `model_renderer::render(const view::instance&, instance_flags)` |
| [model_renderer.cpp](../src/hyperlib/renderer/model_renderer.cpp) | Собственное тело перенаправления рендера моделей | `model_renderer::render` (`0x007D1C40`) → `0x007C45C0` |
| [particle_renderer.hpp](../src/hyperlib/renderer/particle_renderer.hpp) | Интерфейс отрисовки частиц | `particle_renderer::render(const view::instance&)` |
| [particle_renderer.cpp](../src/hyperlib/renderer/particle_renderer.cpp) | Мост к системе эмиттеров | вызов `0x0075AA10` (`__thiscall`) с `&emitter::system::instance` |
| [poly_manager.hpp](../src/hyperlib/renderer/poly_manager.hpp) | Шаблонный менеджер полигонов (квадов) с D3D-буферами | `e_poly_flags`, `e_poly`, `poly_manager<Vertex>` (`lock`, `unlock`, `allocate`, `render`) |
| [poly_manager.cpp](../src/hyperlib/renderer/poly_manager.cpp) | Пустая единица трансляции шаблона | только включение заголовка |
| [post_process.hpp](../src/hyperlib/renderer/post_process.hpp) | Двойной буфер постобработки | `post_process`, `target_count = 2`, `instance`, `inited`, `current_index_` |
| [post_process.cpp](../src/hyperlib/renderer/post_process.cpp) | Реализация постобработки | `ctor`, `dtor`, `apply`, `do_motion_blur`, `do_uves_over_cliff`, `do_uves_over_cliff_darken`, `get_current_texture/surface`, `get_next_texture/surface`, `rotate_current_surface`, `can_do_noise` |
| [rain_renderer.hpp](../src/hyperlib/renderer/rain_renderer.hpp) | Состояние дождя и его рендерер | `curtain_status`, `rain_wind_type`, `on_screen_rain_entry`, `on_screen_rain`, `rain`, `rain_renderer` |
| [rain_renderer.cpp](../src/hyperlib/renderer/rain_renderer.cpp) | Буферы дождя и мосты | `rain::update_and_render` (мост `0x007D8240`), конструктор/деструктор буферов, `rain_renderer::render` (мост `0x00722CB0`), `ctor`, `dtor` |
| [renderer.hpp](../src/hyperlib/renderer/renderer.hpp) | Интерфейс кадрового рендерера и глобальные флаги | `renderer` (`set_render_target`, `reset`, `render`), множество `static inline` ссылок на адреса |
| [renderer.cpp](../src/hyperlib/renderer/renderer.cpp) | Оркестрация кадра, целей рендера, мира и фронтенда | `reinit_window_params`, `init/open/close_render_targets`, `update_view_instances`, `update_render_views`, `update_headlight_views`, `update_world_lights`, `update_sun_moon`, `render_world`, `render_fe`, `wait_render`, `reset`, `render` |
| [screen_effect.hpp](../src/hyperlib/renderer/screen_effect.hpp) | Эффекты экрана и наборы текстур уменьшенного разрешения | `screen_effect` (`downscale`, `control`, `type`, `inf`, `def`, `db`), `acquire_texture_1/2/3`, `acquire_surface_1/2/3` |
| [screen_effect.cpp](../src/hyperlib/renderer/screen_effect.cpp) | Создание текстур и гауссовых ядер | конструктор/деструктор, `clear`, `get_downscale_2x2_offsets`, `get_downscale_4x4_offsets`, `get_gauss_blur_kernal_5x5`, `get_bloom_kernal_params`, `set_gaussian_kernals`, `downsample_2x2_texture`, `downsample_4x4_texture`, `gauss_blur_5x5_texture`, `multipass_gauss_blur`, `blend_textures` |
| [skid_renderer.hpp](../src/hyperlib/renderer/skid_renderer.hpp) | Интерфейс отрисовки следов | `skid_renderer::render(const view::instance&)` |
| [skid_renderer.cpp](../src/hyperlib/renderer/skid_renderer.cpp) | Отрисовка следов через `effect_world_prelit` | `set_current_pass(0u)`, собственное тело `0x0079D6A0`, `finalize` |
| [sky_renderer.hpp](../src/hyperlib/renderer/sky_renderer.hpp) | Скайдоум и таблица включения по типам видов | `sky_renderer` (`view_type`, `draw_skydome`, `render`), `skydome` |
| [sky_renderer.cpp](../src/hyperlib/renderer/sky_renderer.cpp) | Отрисовка скайдоума с масштабом и вращением | `draw_skydome`, `render` |
| [streak_renderer.hpp](../src/hyperlib/renderer/streak_renderer.hpp) | Световые «полосы» и их список | `light_streak` (`state`), `streak_renderer` |
| [streak_renderer.cpp](../src/hyperlib/renderer/streak_renderer.cpp) | Обход списка полос и нативный рендер | `streak_renderer::render(light_streak&, const view::instance&)` (`0x0074E540`), `render(const view::instance&)` |
| [targets.hpp](../src/hyperlib/renderer/targets.hpp) | Цели рендера и `render_view` | `render_target`, `player_render_target`, `vt_render_target`, `reflection_render_target`, `flailer_render_target`, `rvm_render_target`, `shadowmap_render_target`, `pip_render_target`, `motion_blur_render_target`, `env_map_render_target`, `env_*_render_target`, `render_view` |
| [targets.cpp](../src/hyperlib/renderer/targets.cpp) | Создание/освобождение поверхностей и обновление `render_view` | `render_target::ctor`, `open`/`close` целей, `render_view::update` и геттеры |
| [time_of_day.hpp](../src/hyperlib/renderer/time_of_day.hpp) | Модель времени суток и параметров освещения | `time_of_day` (`type`, `params`), `instance` |
| [time_of_day.cpp](../src/hyperlib/renderer/time_of_day.cpp) | Расчёт времени, направления солнца и смешивания освещения | `time_of_day::time_of_day`, `update_time`, `update`, `init`; при ненулевом байте `00B74DF9` метод `update_time` задаёт время 0,5. Цвета вычисляют `sample_lighting` и `apply_lighting` |
| [vehicle_render_conn.hpp](../src/hyperlib/renderer/vehicle_render_conn.hpp) | Интерфейс отрисовки транспорта | `vehicle_render_conn::render_fe`, `render_world`, `render_flares`, `point_owner::collect_position_marker_nodes`, `point_owner::update_light_scalars`, `point_owner::flare_submission_body`, `flare_submit_node` |
| [vehicle_render_conn.cpp](../src/hyperlib/renderer/vehicle_render_conn.cpp) | Отрисовка транспорта | Обход объектов мира в C++, нативные вызовы для меню и бликов, сбор узлов бликов из маркеров модели |
| [view.hpp](../src/hyperlib/renderer/view.hpp) | Вид, его платформенные данные и режим вида | `clipping_plane_type`, `clipping_planes`, `view::platform_info`, `view::platform_interface`, `view::base`, `view::instance`, `view::mode` |
| [view.cpp](../src/hyperlib/renderer/view.cpp) | Отсечение, матрицы, световой контекст, рендер модели, режимы | `get_visible_state_sb`, `get_screen_position`, `shadow_map_cull`, `calculate_pixelation`, `calculate_view_matrices`, `get_flare_intensity`, `is_in_a_tunnel`, `get_camera_mover`, `get_screen_depth`, `setup_world_light_context`, `view::instance::render`, `view::mode::current/update/maybe_change` |
| [visual_treatment.hpp](../src/hyperlib/renderer/visual_treatment.hpp) | Состояние визуальной обработки | `visual_treatment` (`look`, `look_effect`, `look_effect_target`), `instance` |
| [visual_treatment.cpp](../src/hyperlib/renderer/visual_treatment.cpp) | Мосты к нативной визуальной обработке | `motion_blur` (`0x00726430`, контракт `studied`: гейты `[0x00AB0908]`/`0x007133C0`, `DownScale2x2ForMotionBlur`, 3 pass'а по `[0xA63FE0/FEC/FF8]`, `0x0072C9B0`, `composite_blur`, restore `[0x00AB0BA4]=0`/`[0x00A65260]=7`/`+0xE4(0xA8,7)`), `uves_over_cliff` (`0x007268E0`), `uves_over_cliff_darken` (`0x00726A00`), `final_render` (`0x00726AF0`), `update` (`0x007D2470`) |
| [window.hpp](../src/hyperlib/renderer/window.hpp) | Окно и пресет разрешения гонки | `window::get_resolution`, `instance`, `racing_resolution` |
| [window.cpp](../src/hyperlib/renderer/window.cpp) | Таблица разрешений | `window::get_resolution` |
| [world_renderer.hpp](../src/hyperlib/renderer/world_renderer.hpp) | Очередь моделей мира, strip'ы и порядок отрисовки | `strip`, `rendering_model`, `rendering_order`, `world_renderer` |
| [world_renderer.cpp](../src/hyperlib/renderer/world_renderer.cpp) | Сортировка, отрисовка, теневой prepass | `render_internal`, `draw_indexed_primitive`, `create_rendering_model`, `create_rendering_strip`, `compute_sort_key`, `reset`, `render`, `depth_prepass` |
| [env_map_renderer.hpp](../src/hyperlib/renderer/per_view/env_map_renderer.hpp) | Интерфейс рендера envmap-вида | `env_map_renderer::render` |
| [env_map_renderer.cpp](../src/hyperlib/renderer/per_view/env_map_renderer.cpp) | Рендер грани envmap | `env_map_renderer::render` |
| [main_view_renderer.hpp](../src/hyperlib/renderer/per_view/main_view_renderer.hpp) | Интерфейс основного вида | `main_view_renderer::render` |
| [main_view_renderer.cpp](../src/hyperlib/renderer/per_view/main_view_renderer.cpp) | Основной проход вида: небо, мир, транспорт, эффекты, частицы | `main_view_renderer::render` |
| [pip_renderer.hpp](../src/hyperlib/renderer/per_view/pip_renderer.hpp) | Интерфейс PIP-вида | `pip_renderer::render` |
| [pip_renderer.cpp](../src/hyperlib/renderer/per_view/pip_renderer.cpp) | Рендер picture-in-picture | `pip_renderer::render` |
| [reflection_renderer.hpp](../src/hyperlib/renderer/per_view/reflection_renderer.hpp) | Интерфейс отражения дороги | `reflection_renderer::render` |
| [reflection_renderer.cpp](../src/hyperlib/renderer/per_view/reflection_renderer.cpp) | Рендер отражения и размытие бликов | `reflection_renderer::render` |
| [rvm_renderer.hpp](../src/hyperlib/renderer/per_view/rvm_renderer.hpp) | Интерфейс заднего вида | `rvm_renderer::render` |
| [rvm_renderer.cpp](../src/hyperlib/renderer/per_view/rvm_renderer.cpp) | Рендер rear-view mirror | `rvm_renderer::render` |

## Контракты и инварианты

### Размеры и раскладка (`ASSERT_SIZE`)

Проект фиксирует размеры статическими проверками:

- `e_poly` = `0xA0`, `poly_manager<char>` = `0x20` ([poly_manager.hpp](../src/hyperlib/renderer/poly_manager.hpp)).
- `on_screen_rain_entry` = `0x1C`, `on_screen_rain` = `0x234`, `rain` = `0x5180`, `rain_renderer` = `0x44` ([rain_renderer.hpp](../src/hyperlib/renderer/rain_renderer.hpp)).
- `screen_effect::inf` = `0x0C`, `screen_effect::def` = `0x50`, `screen_effect::db` = `0x1E8` ([screen_effect.hpp](../src/hyperlib/renderer/screen_effect.hpp)).
- `light_streak` = `0x50` ([streak_renderer.hpp](../src/hyperlib/renderer/streak_renderer.hpp)).
- `render_target` = `0x1C`, `render_view` = `0x1E0` ([targets.hpp](../src/hyperlib/renderer/targets.hpp)).
- `time_of_day::params` = `0x90`, `time_of_day` = `0x170` ([time_of_day.hpp](../src/hyperlib/renderer/time_of_day.hpp)); локальный `lighting_params` в `.cpp` = `0xA0` ([time_of_day.cpp](../src/hyperlib/renderer/time_of_day.cpp)).
- `visual_treatment::look_effect` = `0x10`, `visual_treatment::look_effect_target` = `0x10`, `visual_treatment` = `0xD0` ([visual_treatment.hpp](../src/hyperlib/renderer/visual_treatment.hpp)).
- `strip::vertex` = `0x18`, `strip` = `0x604`, `rendering_model` = `0x68` ([world_renderer.hpp](../src/hyperlib/renderer/world_renderer.hpp)).
- `clipping_planes` = `0x60`, `view::platform_info` = `0x1A0`, `view::base` = `0x60`, `view::instance` = `0x80` ([view.hpp](../src/hyperlib/renderer/view.hpp)).

`e_poly` выровнен на `0x10`, `render_view` и `view::instance` также имеют явное выравнивание (`__declspec(align(0x10))`). Точное соответствие выравнивания конкретной x86-сборке отдельно не подтверждено.

### Порядок кадра

`renderer::render` ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp)) задаёт наблюдаемый порядок:

1. `shader_lib::reset`, сброс текущего эффекта, инициализация `time_of_day` при флаге.
2. При `reinit_renderer` — освобождение и пересоздание библиотеки шейдеров, пересоздание параметров present, `renderer::reset`.
3. `view::mode::maybe_change`, настройка `texture::mipmap_strip_count`, при необходимости `setup_car_env_map`.
4. `update_headlight_views`, `update_view_instances`, `update_render_views`, `shader_lib::set_headlights`, `reset_renderer_state`.
5. Проверка `wants_renderer_reset`; при необходимости `reset` и ожидание до 50 мс.
6. Иначе: `begin_scene`, установка player-цели, обновление мировых источников света (если не проигрывается фильм), `render_world`, `world_renderer::render`, фото, `render_fe`, `end_scene`.
7. Скриншот, `wait_render`, `update_animations`, сброс буферов и пула кадра, инкремент `global::frame_counter`, `world_renderer::reset`, курсор, гамма.

`renderer::render_world` выполняет: `pre_display`, `time_of_day::update_time`, `update_sun_moon`, настройку куллера, отражения дороги, envmap-виды, `world_renderer::render`, `rvm_renderer`, `main_view_renderer` для player1 и player2, `pip_renderer`, `post_process::apply`.

`renderer::set_render_target` сначала вызывает `world_renderer::render()`, то есть очередь моделей сбрасывается перед сменой цели; затем ставятся target и depth-stencil, выполняется очистка, viewport и обновляется `render_target::current`. Это важный инвариант: смена цели не изолирована от очереди мира.

### Владени�� очередью мира

`world_renderer::rendering_models_` — статический `array<rendering_model, 0x1000>` по адресу `0x00AB2780`, а `rendering_orders_` — указатель по `0x00B1DB90`. Записи создаются только при `rendering_model_count_ < rendering_models_.length()` ([world_renderer.cpp](../src/hyperlib/renderer/world_renderer.cpp)). `render_internal` и `depth_prepass` в конце обнуляют счётчик. Модель хранит сырые указатели на `geometry::mesh_entry`, `geometry::solid`, `effect`, световой контекст, матрицы и текстуры; это временная очередь прохода, а не устойчивый список объектов сцены.

### Буферы и индексы

- `poly_manager` создаёт динамический vertex buffer и managed index buffer; шаблон индексов `0,1,2,0,2,3` на каждый квад. `allocate` возвращает `nullptr`, если менедже�� не заблокирован или достигнут `max_polies_`; `lock` использует `D3DLOCK_DISCARD` и обнуляет `poly_count_`.
- `rain_renderer` держит два vertex buffer (двойная буферизация) и один index buffer; шаблон индексов `3,0,1,1,2,3`. Размер vertex buffer — `vertex_size_ * (max_vertices_[i] + 10u)`.
- `post_process` держит `target_count = 2` текстур и поверхностей; переход к следующему индексу выполняется по маске при степени двойки или по модулю.

### Отсечение и матрицы

`view::instance::calculate_view_matrices` при наличии камеры копирует view-матрицу, строит projection и non-jittered projection (со смещением near/far на `0.005`), пересчитывает `view_projection` и, только при `calculate_frustum = true`, строит плоскости отсечения и non-jittered произведение. При отсутствии камеры только `view_matrix` и `projection_matrix` становятся identity; остальные поля не очищаются ([view.cpp](../src/hyperlib/renderer/view.cpp)). `render_view::update` аналогично обновляет матрицы только при `pinfo != nullptr`, а `has_camera` сбрасывается отдельно при отсутствии камеры ([targets.cpp](../src/hyperlib/renderer/targets.cpp)). Подробнее о видах и камерах — [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md).

### Скайдоум

`sky_renderer::draw_skydome` использует таблицу `view_type_to_sky_enabled_table_` и масштабы: player `1.0`, reflection `0.06` с отражением знака `m33`, поворотом и смещением Z `130.0`; для `player1_rvm`/`player1_pip` масштаб `0.015`, для envmap-видов `0.02`. Для player1/player2/player1_rvm дополнительно проверяется `draw_sky_in_main_views_` и применяется `sky_additive_scale_`. Вращение неба обновляется от `global::world_time_elapsed * 300.0f`. В [sky_renderer.hpp](../src/hyperlib/renderer/sky_renderer.hpp) `rotate_skydome_` и `draw_sky_in_main_views_` объявлены по одному адресу `0x00A7335C`; то есть это два имени одного хранилища, а не два независимых флага.

## Нативные адреса и мосты; что реконструировано

Часть модулей в проекте реализована на C++ заново, часть является тонкой обёрткой над функциями исполняемого файла.

**Мосты к нативным функциям (реконструкция вызова, а не логики):**

- `model_renderer::render` → собственное тело `0x007D1C40` (`ev_fae7d7f4...`: `__cdecl(view, flags)` передаёт `(view, flags, 1, 1)` в нативный `0x007C45C0`) ([model_renderer.cpp](../src/hyperlib/renderer/model_renderer.cpp)).
- `particle_renderer::render` → `0x0075AA10` с `emitter::system::instance` ([particle_renderer.cpp](../src/hyperlib/renderer/particle_renderer.cpp)).
- `rain::update_and_render` → `0x007D8240`; `rain_renderer::render` → `0x00722CB0` ([rain_renderer.cpp](../src/hyperlib/renderer/rain_renderer.cpp)).
- `renderer::setup_car_env_map` → `0x007D5C60` (`studied`: gates `[0x00B4AFD4]`/`[0x00B77970]`, vfn+0x10/+0x20 либо цепочка `0x0042B490→+4→+0x54→+0x20`, `[0x00B77CF0/4/8]`, `0x00401390(&B77CF0,&B77CF0,&A7A590)`, общий хвост `0x0070DF60`/`0x007218A0`); `update_animations` → собственное тело `0x007A1330` (`ev_6e1688df...`: два слота `0x00B4B000`/`0x00B4B080`, байт `[slot-0x64]`, `__thiscall RET 0x4` вызовы `0x0079C1B0([slot],0x3D088889)` и при ненулевом `[0x00B69C54]` обнуление глобала + `0x0079C320([slot],0x00B5A150)`); `pre_display` → `0x0074E350` (`studied`: 2×`0x0074E270`, 2×`0x0073A3D0`, `0x007A34F0`, no-op `0x0055A740`, `0x007474D0`, перенос `[0x00B4AFF0/4/8]` в `[0x00B42E70/9C/A0]` и `[0x00A6C09C]=1.0f-uint32_to_float([0x00B4AFF8])*0.2f` с upper-clamp `0.25f` при `>=`/equal/unordered); `render_fe` → `0x00730CB0`; `make_screenshot` → собственное тело `0x00710750` (`ev_f4732b99...`: цикл без границ по `sprintf`/`fopen`/`fclose` через IAT `0x009C1228/84/80`, формат `"%snfscarbon%03d.jpg"` @`0x009E890C`, режим `"rb"` @`0x009D9FA8`, затем `0x0086B2C0(buffer, 1, [0x00AB0900], 0, 0)` (`JMP [0x009C1568]`, `__stdcall RET 0x14`) на первом отсутствующем файле; `fclose` читается из IAT на каждой итерации); `handle_cursor` → собственное тело `0x007316A0` (`ev_7e5cf482...`: `0x00731580`, `[0x00B1F634+0x1C]=0x0067A650()`, три побайтовых edge-блока по `0x0067A620/630/640` с порядком записей `+0x21/+0x22/+0x20`, `+0x24/+0x25/+0x23`, `+0x27/+0x26/+0x28`); `reset` → `0x0072B370` (если не задан `HYPER_USE_CUSTOM_RENDERER_RESET`) ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp)).

- `renderer::update_headlight_views` восстановлена по `0x0074A4E0` и связанным функциям настройки камеры. Детали и ограничения приведены в [документации плагина](RENDER_CAMERA_LIGHTS.md).
- `visual_treatment::update` (`0x007D2470`, `ev_84b4efd0...`, `studied`, нативный мост): gate `[0x00A9E86C]->vfn+4`, поиск в `[0x00A9FF5C]` по `obj->vfn30()==[view+8]`, `0x0060CB50`, копирование `camera+0xB0..0xBC` в `this+0x10..0x1C`, pulse `[0x00B4D964]`/`this+0x78`, `state 0/1/2` с `0x007C85E0`, radial `this+0x7C`, over-cliff при `this+0x98!=0` и `[0x00A99BBC]==6` (`t=[0x00A99C60]*[0x009C2664]`, порог `[0x009EF1F4]`, `f=(t-this+0x40)*2`, clamp `[0,1]`), иначе сброс `+0x20..+0x2C`. Часть смещений `.hpp` (`+0x78/+0x7C/+0x8C`) расходится с наблюдаемыми полями; x87/NaN не закрыты.
- `eInitFEEnvMapPlat` (`0x0070FCF0`, `ev_adc080c0...`, `studied`, нативный мост в `renderer::reset` при `HYPER_USE_CUSTOM_RENDERER_RESET`): при `[0x00A63E77]!=0` (`options::envmap_textures_enabled`) обнуляет byte `[0x00AB0734]` и делает 6 итераций по таблице граней `[0x00A63DF0..0x00A63E08)` (`XPOS..ZNEG`): `state=0x00572BA0([0x00A97A7C]+0xD8)`, `prefix=0x00572C20(state)` (`RET 4`), `"%s_%s"` @`0x009D1558` через `0x00475C10`, `hash=0x00471050`, `0x00560080(&hash,1,&0x0070FC10,0,0,-1)`; `ADD ESP,0x2C` на итерацию. Колбэк `0x0070FC10` и семантика `AB0734`/`A941B4` не закрыты, тело не перенесено.
- `skid_renderer::render` (`0x0079D6A0`, `ev_1a8936c7...`) обходит круговой список `0x00B70648`, сохраняя `next` до вызовов; при `0x00559D00(...) > 10` и `0x00559BD0(...,0) != 0`, если `[0x00A62F00] - [node+0x14] > 0x12C`, обновляет `[node+0x14]` и переносит узел в голову; затем вызывает `0x0079D5A0(view, node)`. Вокруг — `effect_world_prelit::set_current_pass(0u)` и `finalize()` ([skid_renderer.cpp](../src/hyperlib/renderer/skid_renderer.cpp)).
- `streak_renderer::render(light_streak&, ...)` → `0x0074E540` ([streak_renderer.cpp](../src/hyperlib/renderer/streak_renderer.cpp)).
- В `vehicle_render_conn::render_fe` и `render_flares` перенесены обходы из `007E0F00` и `007CCAD0`. [Условия отражения, история и границы точности](RENDER_CAMERA_LIGHTS.md#проходы-машин). Для `render_world` [реализованы оба обхода](../src/hyperlib/renderer/vehicle_render_conn.cpp) из `007CCA20`. Сначала `007BF7C0` читает массив `00B77DB4` с числом записей в `00B77DBC`. Метод по смещению `+0C` таблицы виртуальных функций получает вид и 32-битное значение reflection. Затем массив `00AA269C` со счётчиком `00AA26A4` обходится через метод `+50` только с видом. Пустой первый массив не отменяет второй проход.
- В обоих циклах объект передаётся через ECX. Вызов виртуального метода может менять конец массива, поэтому после него перечитываются база и число записей. Текущий адрес слота продвигается на четыре байта. Перенос массива с инвалидированием текущей позиции не поддержан. Конкретные классы и тела виртуальных методов не установлены. Основной вид, зеркало и PIP вызывают C++ с `reflection=false`. Новый перехват оригинального входа не устанавливается.
- `vehicle_render_conn::point_owner::collect_position_marker_nodes` повторяет `0x007CB9F0` и не подключён к существующим путям. [Контракт узлов списка +0x458](RENDER_CAMERA_LIGHTS.md#список-узлов-бликов-из-маркеров-модели) и порядок вызовов в `0x007E55E0` сверены с сохранённой выгрузкой; осознанное отклонение — defensive return при нулевом выделении.
- В [vehicle_render_conn.cpp](../src/hyperlib/renderer/vehicle_render_conn.cpp) путь `point_owner::destroy` вызывает `destroy_car_contents` вместо перехода в `007D5280`. Сам владелец освобождается после возврата только при установленном младшем бите. Указатель из возвращаемого значения после освобождения использовать для чтения нельзя. Нового перехвата нет.
- `vehicle_render_conn::point_owner::update_light_scalars` повторяет `0x007CB6F0` (4 итерации скаляров `+0x460..+0x46C`, отношения `+0x480/+0x490`, обнуление `+0x4A0/+0x4A4`), не подключено к путям; внешние нативные помощники и открытая семантика контейнера `+0x324C` перечислены в [очереди](RECONSTRUCTION_QUEUE.md).
- `vehicle_render_conn::point_owner::flare_submission_body` частично восстанавливает `0x007CBC40` (7 stack-аргументов, `RET 0x1C`) и использует состояние `flare_channels` и отправку через `flare_submit_node`. Контракт префильтра, слота кадра, фильтров, per-key инкрементов счётчиков и 10-аргументной отправки приведён в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md#отбор-бликов-в-007cbc40); метод не подключён к путям вызова, внешние нативные callee не реконструированы.
- `visual_treatment` методы → `0x00726430`, `0x007268E0`, `0x00726A00`, `0x00726AF0`, `0x007D2470` ([visual_treatment.cpp](../src/hyperlib/renderer/visual_treatment.cpp)). Контракты двух линейных UVES-проходов установлены по REA, но тела не перенесены (`studied`, нативные мосты сохранены; слоты vtable и назначение глобалов не доказаны); контракт `0x007D2470 update` приведён отдельным пунктом выше:
  - `0x007268E0 uves_over_cliff` (`ev_47da7a84...`, `__thiscall(this, view_id)`, `RET 0x4`, `view_id` не читается): `[0x00AB0B70] += 0.01f` (x87, константа `0x009C2938`), `[0x00A65260]=0xF`; 3 вызова слота `+0xE4` у `[0x00AB0ABC]` с `(7,0)`, `(0xE,0)`, `(0xA8,0xF)`; через `[0x00B42FE8]+0x44` вызовы `+0x88` с `&this->fade_color` (+0x10), с `&[0x00AB0B70]` и `+0xD0` с `[0x00AB0690]`; `0x00723600("uvesovercliff")`; `+0xC`, `+0x108`, `+0x14`, `+0x10C`; затем `[0x00AB0BA4]=0` внутри `0x00723600`, restore `+0xE4(7,1)` и `+0xE4(0xE,1)` (состояние `0xA8` здесь не восстанавливается).
  - `0x00726A00 uves_over_cliff_darken` (`ev_93ce0d54...`, `__thiscall(this, view_id)`, `RET 0x4`, `view_id` не читается): `SetRenderState(7,0)`, `(0xE,0)`, `(0xA8,0xF)` с `[0x00A65260]=0xF`; бинды через `[0x00B42FE8]+0x44` (`+0x88` с `&this->fade_color_over_cliff` +0x20, `+0xD0` с `[0x00AB0690]`); `0x00723600(0, "uvesovercliffdarken" @0x009E998C, 0)`; `+0xC` у `[ESI]`; restore `(7,1)`, `(0xE,1)`; финал `+0x108`, `+0x14`, `+0x10C` и `[0x00AB0BA4]=0`.
- [Выборка и смешивание](../src/hyperlib/renderer/time_of_day.cpp) восстановлены по `0x007F0C00` и `0x007F0EB0`. Вызовы из `0x007F12A0` передают по значению `cloud_intensity` (+0x140) для выборки и `cloud_desired` (+0x144) для смешивания. Итог записывается начиная с `current` (+0x20). Обе стадии вычисляют `from + (to - from) * blend` без дополнительного ограничения коэффициента. Побитовое совпадение с x87 не проверялось.
- В [timeofdaylighting::layout](../src/hyperlib/vault/attrib.hpp) по использованию в выборке восстановлены RGB specular, diffuse, ambient, haze и `some_color` по смещениям +0x00, +0x10, +0x20, +0x30 и +0x40. Далее идут коэффициенты distance, haze, sky, env и car spec по +0x50, +0x54, +0x58, +0x5C и +0x60. Внешнему коду нужно заменить обращения к прежним `fogHaze_color` и `fixed_function_sky_color` с учётом назначения данных. Исходные имена VLT по смещениям не установлены.
- RGB неба выбирается по ключу `0x1D76EA96`, рассеяние по `0x00756239`, спад по `0x2EF8A8BF`. Для каждого ключа сначала запрашивается конечный профиль, затем начальный, индекс 0. При пустом результате игра вызывает `0x00678410` (`utils::zero_buffer`) с размером 16 или 4 байта; натив игнорирует аргумент и возвращает константный указатель `0x00A989D8` (статический нулевой буфер). [Записи REA](../.agents/skills/hyperlinked-reconstruction/references/evidence.md).
- `sin_radians` повторяет преобразование угла из `0x0046DCD0`. В `007F1080` неупорядоченное сравнение оставляет сохранённое время и направление хода без изменений, но для угла берётся нижняя граница (0,35 в меню или 0,05 в игре). Направление солнца и оси камеры используют [math::normalize_direction](../src/hyperlib/math.cpp) по `0046F760`. При нулевой длине результат равен (1, 0, 0), компонент W направления остаётся нулём.
- В `007F12A0` высота солнца ограничена диапазоном 0,25–0,5. При NaN выбирается 0,25 и `cloud_desired` равен 1. `00710B10` (`ev_ae409199...`, 5 инструкций: `MOV ECX,[0x00A65394]; XOR EAX,EAX; TEST ECX,ECX; SETNZ AL; RET`) проверяет всё поле `visual_treatment` и возвращает `AL = (DWORD != 0)`; в C++ это `visual_treatment_enabled()` в [time_of_day.cpp](../src/hyperlib/renderer/time_of_day.cpp). Сначала выбираются сумеречные профили, затем дневные. Смешивание идёт от дневного результата к сумеречному. После записи RGB по `007F13BD` альфа окружающего света получает 4.
- `view::platform_interface::shadow_map_cull` — C++ путь, вызываемый из `view::instance::render` под detour `0x00729320`. Ghidra evidence для `0x0071EF30` подтверждает gate, необычное копирование `bbox_max.x` во все max-поля, обработку результата `0x00716060` как `0` против ненулевого, а также detailed sphere/counter path. На нулевой ветви C++ теперь вызывает нативный `0x00714FD0`, сохраняя его x87 операции и границы float stores, затем `0x00715F50`; оба helper-а остаются нативными. Это частичная реконструкция, не полностью восстановленное C++ тело. Evidence и ограничения — в [RENDER_RECONSTRUCTION_HANDOFF.md](RENDER_RECONSTRUCTION_HANDOFF.md).

**Реконструировано на C++ по исходникам:** оркестрация кадра и целей рендера в `renderer.cpp`; создание и освобождение D3D-ресурсов в `targets.cpp`, `post_process.cpp`, `screen_effect.cpp`, `rain_renderer.cpp`; математика времени суток и смешивания освещения; очередь, ключ сортировки и отрисовка мира в `world_renderer.cpp`; проходы per-view; расчёт матриц вида и плоскостей отсечения; гауссовы ядра `screen_effect`.

**Адресные глобальные переменные** (`static inline ... = *reinterpret_cast<...>(адрес)`) являются обёртками над памятью игры, а не доказанными экспортами DLL: `view::instance::views` (`0x00B4AF10`), `view::platform_info::infos` (`0x00B1A780`), `render_view::views` (`0x00B47A90`), `render_target::targets` (`0x00AB04D0`), `post_process::instance` (`0x00AB0678`), `screen_effect::instance` (`0x00B42F3C`), `rain_renderer::instance` (`0x00AAF558`), `time_of_day::instance` (`0x00B77F34`), `visual_treatment::instance` (`0x00AB0B80`), `window::instance` (`0x00B1DBF4`), `light_streak::list` (`0x00B4BF60`), `sky_renderer::skydome` (`0x00B77910`).

**Порядок очистки автомобиля на штатном пути**

1. При пустом `+3F0` материалы пропускаются. Байт настроек `+470` разрешает возврат данных основного материала в пул `00AB0974`. При установленном `+471` проверяются второй материал и его данные, но освобождается снова основной. Если первая ветвь уже очистила его поле, повторного возврата нет. Оригинал требует действительного основного материала при срабатывании второй ветви. Затем очищается `+3F0`.
2. Для каждой из 90 деталей обходятся выбранные LOD от `+30C8` до `+30CC` включительно. В строке пять 32-битных слотов. После удаления двух битов метки модель с ненулевым ключом снимает привязки и возвращается в пул `00B74C04`. При нулевом ключе очищается только слот. Остальные уровни не возвращаются в пул этим проходом.
3. После обнуления байта `+2CA6` и слова размером четыре байта `+2CA8` вызывается первый виртуальный метод непустого объекта `+44C` с аргументом 1. Поле очищается после вызова. Затем пакет `+13E0` отсоединяется от глобального списка, а встроенные источники `+1414` снимаются по текущему счётчику профилей. Нужны согласованные счётчик и фактически связанные записи.
4. При выходе из функции `car_member_cleanup` разрушает экземпляр атрибутов по `+3248` и снимает привязки 252 встроенных моделей в обратном порядке. Два пустых нативных деструктора света не требуют действий. Оставшиеся узлы списка пакета освобождаются через `006A1590`. Затем обнуляются 450 слотов без повторного возврата моделей, очищаются 28 списков точек через пул `00B74C34`, узлы маркеров по `+458` возвращаются в `fast_mem` по 48 байт.

**Если очистка прервалась.** В таблице MSVC `00A4294C` семь состояний. В C++ шесть отдельных объектов `car_member_cleanup` создаются в порядке, обратном очистке. Седьмое действие EXE вызывает пустой деструктор `0074B8A0` для двух источников. При исключении из очистки моделей остаются пакет, слоты, списки точек и маркеры. Атрибуты повторно не разрушаются.

В `release_reverse` число оставшихся элементов уменьшается перед вызовом. Например, если в массиве из четырёх элементов обработка индекса 2 прервалась после успешной обработки 3, при раскрутке остаются 1 и 0. Исходные индексы 2 и 3 повторно не вызываются. Второе исключение C++ при разрушении остатка приводит к завершению процесса. В EXE это путь `0087EBB2 → 0087EBCA → 0087F22A` через импорт `terminate`. Обработка аппаратных исключений и возможный повтор очистки остатка списка при ошибке внутри `006A1590` не установлены.

**Вложенный объект по +44C.** Если первый виртуальный метод равен `007E6F00`, `destroy_car_attachment` применяет восстановленное тело. Для другой таблицы с иным методом сохранён виртуальный вызов. Владелец передаёт 1. Флаг 2 сохраняет память объекта, флаг 3 освобождает её через `006A1590`. В обоих случаях возвращается исходный адрес.

Конструктор `007E5360` заполняет две группы. Деструктор `007E5450` восстанавливает таблицу `009F2654` и проходит 23 указателя от `+34h`. Для непустого указателя он обнуляет поле записи `+Ch`, возвращает запись в пул `00B74DA0` и очищает слот. Второй проход начинается с `+Ch` объекта и использует фактический счётчик `+8`, включая пустые слоты. При создании заполняются десять мест. Для каждой существующей записи конец диапазона становится равным началу. Если занято 8 байт из 20, в `fast_mem` возвращаются все 20 байт. Затем запись возвращается в отдельный пул `00B74DA4`. При выходе восстанавливается базовая таблица `009F1184`. Назначение самих записей не установлено.

## Владение, время жизни и потоки

- **D3D-ресурсы.** Владельцы — соответствующие объекты: `render_target` и производные, `post_process`, `screen_effect`, `poly_manager`, `rain_renderer`. Освобождение выполняется в `close()`/деструкторах; при потере устройства `renderer::reset` закрывает цели, уничтожает объекты и создаёт их заново ([renderer.cpp](../src/hyperlib/renderer/renderer.cpp), [targets.cpp](../src/hyperlib/renderer/targets.cpp)). Порядок close/open в reset задан кодом, но корректность на всех путях ошибок не доказана.
- **Куча кадра.** Матрица неба и световой контекст выделяются из `frame_pool`; пул сбрасывается в конце `renderer::render`. Указатель может остаться ненулевым, но после сброса его нельзя считать действительным ([sky_renderer.cpp](../src/hyperlib/renderer/sky_renderer.cpp), [view.cpp](../src/hyperlib/renderer/view.cpp)).
- **Очередь мира.** Сырые указатели на геометрию, эффекты и текстуры живут только в пределах прохода; после `render`/`depth_prepass` счётчик обнуляется. Владение исходными объектами остаётся у сцены/стриминга, а не у `world_renderer`.
- **Списки и цели.** `light_streak::list` и `render_target::targets` адресованы в памяти игры; проект не создаёт для них независимое хранилище.
- **Потоки.** В исходниках нет примитивов синхронизации; `global::frame_counter` инкрементируется обычным `++`. Модель «один поток рендера» выглядит вероятной по структуре, но потокобезопасность и допустимость внешнего доступа к этим данным **unknown**.

## Нерешённое

- Точное соответствие адресов и раскладок конкретной сборке `NFSC.exe`, её базовому адресу и модификациям; идентификатор исследованного файла приведён в [RENDER_CAMERA_LIGHTS.md](RENDER_CAMERA_LIGHTS.md).
- Семантика многих полей и констант: `some_value_00AB0BE8`, `some_value_00AB0BEC`, `some_value_00A65240`, `unknown_[2]` в `rain_renderer`, `data_0x10` в `post_process`, поля `rain` после `data_0x3828`.
- Почему `shadowmap_render_target::resolution_x` и `resolution_y` оба указывают на `0x00715091` (адрес в кодовой секции) и что это означает на практике.
- Совпадение адреса у `rotate_skydome_` и `draw_sky_in_main_views_`: какое имя отражает ��сходный смысл.
- Владелец `frame_delta` (`0x00A99A5C`) неизвестен. `007AA370` (`ev_887b1fdd...`, `MOV AL,[ECX+0x29]; RET`) — thiscall-геттер байта `+29h` без побочных эффектов; в C++ это `fixed_time_flag(owner)` в [time_of_day.cpp](../src/hyperlib/renderer/time_of_day.cpp). Для объекта `00B74DD0` это байт `00B74DF9`. В `00831152 → 007CAFC0` объект получает указатели на записи с меткой `OnlineRacer` по `+8+4*i`. `007BCF9C` устанавливает байт в 1. `007F1080` (вызов в `007F10A2`) передаёт `00B74DD0` в `007AA370`, любое ненулевое значение задаёт время 0,5 в `007F1113`. Это не доказывает наличие сетевого подключения.
- Точные хеши/имена `attrib::gen::timeofdaylighting` и значения четырёх «безымянных» записей.
- Полная эквивалентность per-view проходов оригиналу: код содержит `#TODO` и `#FORCARBON`-вопросы (например, число стадий текстур `8`, несоответствие downscale в отражении, необходимость `world_renderer::render` внутри отражения).
- Потокобезопасность, синхронизация с стримингом и актуальность снимков данных между фазами кадра.
- Поведение при ошибках создания D3D-ресурсов за пределами явно обработанных ветвей.

Сборка и игровые проверки при подготовке этого документа не выполнялись.
