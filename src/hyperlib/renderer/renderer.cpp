#include <hyperlib/global_vars.hpp>
#include <hyperlib/memory/frame_pool.hpp>
#include <hyperlib/gameplay/movie.hpp>
#include <hyperlib/gameplay/photo.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/renderer/renderer.hpp>
#include <hyperlib/renderer/vehicle_render_conn.hpp>
#include <hyperlib/renderer/targets.hpp>
#include <hyperlib/renderer/window.hpp>
#include <hyperlib/renderer/effect.hpp>
#include <hyperlib/renderer/gamma.hpp>
#include <hyperlib/renderer/culling.hpp>
#include <hyperlib/renderer/time_of_day.hpp>
#include <hyperlib/renderer/post_process.hpp>
#include <hyperlib/renderer/screen_effect.hpp>
#include <hyperlib/renderer/depth_of_field.hpp>
#include <hyperlib/renderer/fe_renderer.hpp>
#include <hyperlib/renderer/fog_renderer.hpp>
#include <hyperlib/renderer/rain_renderer.hpp>
#include <hyperlib/renderer/flare_renderer.hpp>
#include <hyperlib/renderer/world_renderer.hpp>
#include <hyperlib/renderer/per_view/rvm_renderer.hpp>
#include <hyperlib/renderer/per_view/pip_renderer.hpp>
#include <hyperlib/renderer/per_view/env_map_renderer.hpp>
#include <hyperlib/renderer/per_view/main_view_renderer.hpp>
#include <hyperlib/renderer/per_view/reflection_renderer.hpp>
#include <cstring>

namespace hyper
{
    bool renderer::reinit_window_params()
    {
        ::HRESULT result;

        if (FAILED(result = directx::reset_parameters()))
        {
            PRINT_FATAL("Unable to reset device, error code 0x%08X", result);

            if (options::antialias_level > 0)
            {
                options::antialias_level = 0;
            }

            std::uint32_t x;
            std::uint32_t y;
            std::uint32_t f = 0u;

            window::get_resolution(x, y);

            directx::create_d3d_present_params(x, y);

            while (FAILED(result = directx::reset_parameters()))
            {
                if (++f >= 3)
                {
                    while (true)
                    {
                        if (window::racing_resolution == 0u)
                        {
                            PRINT_FATAL("Unable to properly reset DirectX device!");

                            return false;
                        }

                        window::racing_resolution--;

                        window::get_resolution(x, y);

                        directx::create_d3d_present_params(x, y);

                        if (SUCCEEDED(directx::reset_parameters()))
                        {
                            break;
                        }
                    }
                }
            }
        }

        return true;
    }

    void renderer::init_render_targets()
    {
        vt_render_target::init();
        player_render_target::init();
        reflection_render_target::init();
        flailer_render_target::init();
        rvm_render_target::init();
        shadowmap_render_target::init();
        pip_render_target::init();
        motion_blur_render_target::init();
        env_x_pos_render_target::init();
        env_x_neg_render_target::init();
        env_y_pos_render_target::init();
        env_y_neg_render_target::init();
        env_z_pos_render_target::init();
        env_z_neg_render_target::init();
    }

    void renderer::open_render_targets()
    {
        player_render_target::open();
        rvm_render_target::open();
        shadowmap_render_target::open();
        env_map_render_target::open();
        motion_blur_render_target::open();
        reflection_render_target::open();
        pip_render_target::open();
    }

    void renderer::close_render_targets()
    {
        player_render_target::close();
        reflection_render_target::close();
        rvm_render_target::close();
        shadowmap_render_target::close();
        pip_render_target::close();
        motion_blur_render_target::close();
        env_map_render_target::close();
    }

    void renderer::setup_car_env_map()
    {
        call_function<void(__cdecl*)()>(0x007D5C60)();
    }

    void renderer::update_view_instances()
    {
        for (size_t i = 0u; i < view::instance::views.length(); ++i)
        {
            view::instance& instance = view::instance::views[i];

            if (instance.active || instance.is_env_map())
            {
                instance.calculate_view_matrices(0.0f, 0.0f, true);
            }
        }
    }

    void renderer::update_render_views()
    {
        for (view_id i = view_id::first; i < view_id::count; ++i)
        {
            render_view::views[i].update(view::instance::views[i]);
        }
    }

    void renderer::update_headlight_views()
    {
        using candidate_object = vehicle_render_conn::world_object;
        const auto read_native = [](std::uintptr_t address, auto& value)
        {
            std::memcpy(&value, reinterpret_cast<const void*>(address), sizeof(value));
        };

        constexpr std::uintptr_t candidates_address = 0x00B77DB4;
        constexpr std::uintptr_t candidate_count_address = 0x00B77DBC;
        constexpr std::uintptr_t headlight_color_address = 0x00B4BE50;
        constexpr std::uintptr_t headlight_direction_scale_address = 0x009EA550;
        constexpr float fallback_distance = 10000.0f;
        constexpr std::uintptr_t candidate_priority_offset = 0x24u;
        constexpr std::uintptr_t candidate_rejected_offset = 0x60u;
        constexpr std::uintptr_t candidate_world_matrix_offset = 0x30u;

        struct queued_candidate
        {
            // Category-2 candidates are used after the scan, so this stores no
            // owner snapshot; their current owner is assumed to remain live.
            std::uintptr_t address = 0u;
        };

        const auto view_for_slot = [](std::uint32_t slot) -> view::instance&
        {
            const view_id id = slot == 0u ? view_id::player1_headlight : view_id::player2_headlight;
            return view::instance::views[id];
        };

        const auto set_candidate_color = [&](std::uint32_t slot, std::uint32_t color)
        {
            // 0x0073FA00 takes slot in ECX and packed color in EAX. No normalization.
            for (std::uint32_t component = 0u; component < 4u; ++component)
            {
                const std::uint32_t nibble = (color >> (component * 8u)) & 0x0Fu;
                const float value = static_cast<float>(nibble);
                const std::uintptr_t address = headlight_color_address + slot * 0x10u + component * sizeof(float);
                std::memcpy(reinterpret_cast<void*>(address), &value, sizeof(value));
            }
        };

        // 0x0074A380 receives the candidate in ECX and the selected view in EAX.
        // It reads [view+0x40] and uses the result without a null check.
        const auto configure_headlight_camera = [&](view::instance& headlight_view, std::uintptr_t candidate_address)
        {
            camera* const headlight_camera = headlight_view.camera;

            // Candidate +0x30 points to a 4x4 native matrix. Only the three
            // vectors observed by 0x74A380 are read, as individual scalars.
            const auto& matrix_slot = *reinterpret_cast<const volatile std::uintptr_t*>(candidate_address + candidate_world_matrix_offset);
            const auto translation_address = matrix_slot;
            vector3 translation;
            vector3 forward;
            vector3 up;
            read_native(translation_address + 0x38u, translation.z);
            read_native(translation_address + 0x34u, translation.y);
            read_native(translation_address + 0x30u, translation.x);

            // 0x0074A3AC reloads the basis pointer after capturing the translation.
            const auto basis_address = matrix_slot;
            read_native(basis_address + 0x08u, forward.z);
            read_native(basis_address + 0x04u, forward.y);
            read_native(basis_address + 0x00u, forward.x);
            read_native(basis_address + 0x20u, up.x);
            read_native(basis_address + 0x28u, up.z);
            read_native(basis_address + 0x24u, up.y);

            // 0x0074A40C, 0x0074A41A and 0x0074A426 each read the scale global.
            const volatile float& direction_scale = *reinterpret_cast<const volatile float*>(headlight_direction_scale_address);

            // x87 reloads the rounded X product for both sums, and the
            // rounded Z product only for the target. Y stays on the stack.
            const float eye_x_offset = static_cast<float>(up.x * direction_scale);
            const double eye_y_offset = static_cast<double>(up.y) * direction_scale;
            const double eye_z_offset = static_cast<double>(up.z) * direction_scale;
            const vector3 eye =
            {
                translation.x + eye_x_offset,
                static_cast<float>(translation.y + eye_y_offset),
                static_cast<float>(translation.z + eye_z_offset),
            };

            const vector3 target_base =
            {
                static_cast<float>(translation.x + forward.x),
                static_cast<float>(translation.y + forward.y),
                static_cast<float>(translation.z + forward.z),
            };
            const vector3 target =
            {
                target_base.x + eye_x_offset,
                static_cast<float>(target_base.y + eye_y_offset),
                static_cast<float>(target_base.z + static_cast<float>(eye_z_offset)),
            };

            matrix4x4 world_to_camera;
            // The original uses x87 intermediates; this C++ path preserves
            // observed stores but may differ at the last rounded bits.
            math::create_look_at_matrix(eye, target, up, world_to_camera);

            headlight_camera->set_camera_matrix(world_to_camera, 0.0f);
            const volatile auto& stop_updating = camera::stop_updating;
            if (!stop_updating)
            {
                std::uint32_t zero = 0u;
                // Native code clears the dword at camera+0x2E0, even though
                // the project's named field there is narrower.
                std::memcpy(reinterpret_cast<void*>(reinterpret_cast<std::uintptr_t>(headlight_camera) + 0x2E0u), &zero, sizeof(zero));
                if (!stop_updating)
                {
                    headlight_camera->current_key.focal_distance = 0.0f;
                }
            }
            headlight_camera->current_key.near_clip = 1.0f;
            headlight_camera->current_key.far_clip = 100.0f;
            if (!stop_updating)
            {
                headlight_camera->current_key.horizontal_fov = 0x390Au;
            }
        };

        const auto update_from_candidate = [&](std::uint32_t slot, const queued_candidate& candidate)
        {
            // 0x0074A55B/0x0074A5D0 pass the fixed view without checking its camera.
            configure_headlight_camera(view_for_slot(slot), candidate.address);

            // 0x0074A562/0x0074A5D7 call 0x007AE740, which reads [owner+0x14E4]
            // without re-checking the owner that may have changed since selection.
            const auto* object = reinterpret_cast<const candidate_object*>(candidate.address);
            set_candidate_color(slot, object->headlight_color());
        };

        const auto update_fallback = [&](std::uint32_t slot)
        {
            camera* const headlight_camera = view_for_slot(slot).camera;
            if (headlight_camera == nullptr)
            {
                return;
            }

            matrix4x4 invalid_view{};
            invalid_view.m44 = -fallback_distance;
            headlight_camera->set_camera_matrix(invalid_view, 0.0f);
            headlight_camera->current_key.position.x = -fallback_distance;
            headlight_camera->current_key.position.y = -fallback_distance;
            headlight_camera->current_key.position.z = -fallback_distance;
        };

        std::uint32_t retained_base = 0u;
        std::uint32_t cursor = 0u;
        std::uint32_t candidate_count = 0u;
        read_native(candidates_address, retained_base);
        cursor = retained_base;
        read_native(candidate_count_address, candidate_count);

        queued_candidate queued[2]{};
        std::uint32_t queued_count = 0u;
        std::uint32_t selected_count = 0u;

        // 0x0074A50E compares the cursor with base+count*4; a null base with a
        // nonzero count still enters the loop and reads the null address.
        while (cursor != retained_base + 4u * candidate_count)
        {
            std::uint32_t candidate_address = 0u;
            read_native(cursor, candidate_address);

            // 0x0074A532 reads [candidate+0x24] without a null check.
            std::int32_t priority = 0;
            read_native(candidate_address + candidate_priority_offset, priority);
            if (priority < 2)
            {
                read_native(candidate_count_address, candidate_count);
                cursor += 4u;
                continue;
            }

            std::uint8_t rejected = 0u;
            read_native(candidate_address + candidate_rejected_offset, rejected);
            if (rejected != 0u)
            {
                read_native(candidate_count_address, candidate_count);
                cursor += 4u;
                continue;
            }

            const auto* object = reinterpret_cast<const candidate_object*>(candidate_address);
            if (object->both_headlights_enabled())
            {
                if (object->headlight_category() == 0u)
                {
                    update_from_candidate(selected_count, { candidate_address });
                    ++selected_count;
                }
                // The second read precedes the capacity check even for a full queue.
                else if (object->headlight_category() == 2u && queued_count < 2u)
                {
                    queued[queued_count++] = { candidate_address };
                }
            }

            if (selected_count == 2u)
            {
                break;
            }

            read_native(candidates_address, retained_base);
            read_native(candidate_count_address, candidate_count);
            cursor += 4u;
        }

        for (std::uint32_t index = 0u; selected_count < 2u && index < queued_count; ++index)
        {
            update_from_candidate(selected_count, queued[index]);
            ++selected_count;
        }

        // The native fallback views are the two fixed headlight view slots.
        // Their camera values are only used when no eligible candidate filled
        // the slot; preserve the corresponding color on this path.
        while (selected_count < 2u)
        {
            update_fallback(selected_count);
            ++selected_count;
        }
    }

    void renderer::update_world_lights()
    {
        for (const view_id id :
        {
            view_id::player1,
            view_id::player2,
            view_id::player1_rvm,
        })
        {
            view::instance& instance = view::instance::views[id];

            if (instance.active)
            {
                instance.setup_world_light_context();
            }
        }
    }

    void renderer::update_animations()
    {
        texture::update_animations();

        // 0x007A1330 (ev_6e1688df..., 0x7A1330..0x7A1377): two slots at
        // 0x00B4B000 and 0x00B4B080, step 0x80 (signed JLE at 0x7A136E).
        // Both callees are __thiscall with one stack dword and RET 0x4.
        for (std::uintptr_t slot = 0x00B4B000u; slot <= 0x00B4B080u; slot += 0x80u)
        {
            if (*reinterpret_cast<const std::uint8_t*>(slot - 0x64u) == 0u)
            {
                continue;
            }

            const void* const first_object = *reinterpret_cast<const void* const*>(slot);
            call_function<void(__thiscall*)(const void*, std::uint32_t)>(0x0079C1B0)(first_object, 0x3D088889u);

            auto& pending = *reinterpret_cast<std::uint32_t*>(0x00B69C54);
            if (pending != 0u)
            {
                // [ESI] is re-read after the first call; the global is cleared before the second.
                const void* const second_object = *reinterpret_cast<const void* const*>(slot);
                pending = 0u;
                call_function<void(__thiscall*)(const void*, std::uint32_t)>(0x0079C320)(second_object, 0x00B5A150u);
            }
        }

        flare_renderer::reset();

        global::fac_flush = 0u;
    }

    void renderer::update_sun_moon()
    {
        float d = 0.677f - 0.14f;
        float z = math::clamp(time_of_day::instance->sun_direction.z - 0.14f, 0.0f, 0.677f - 0.14f);

        renderer::moon_brightness.x = z / d * (1.0f - view::instance::views[view_id::player1].rain->cloud_intensity);
        renderer::moon_brightness.y = (0.9f - 0.1f) * renderer::moon_brightness.x + 0.1f;
    }

    void renderer::reset_renderer_state()
    {
        directx::reset_rendering_states();
    }

    bool renderer::wants_renderer_reset()
    {
        return directx::device()->TestCooperativeLevel() == D3DERR_DEVICENOTRESET;
    }

    void renderer::begin_scene()
    {
        directx::device()->BeginScene();
    }

    void renderer::end_scene()
    {
        directx::device()->EndScene();
    }

    void renderer::pre_display()
    {
        call_function<void(__cdecl*)()>(0x0074E350)();
    }

    void renderer::render_world()
    {
        BENCHMARK();

        if (!options::bone_animations_enabled)
        {
            options::nis_anim_scene_disabled = true;
        }

        renderer::low_quality_flags = static_cast<prepass_flags>(0u);

        if (renderer::world_lod_level_low)
        {
            renderer::low_quality_flags |= prepass_flags::exclude_high_quality;
        }

        renderer::no_shadows = options::shadow_detail == 0u;

        fog_renderer::assign_parameters(fog_renderer::params::instance, view::instance::views[view_id::player1]);

        for (const shader_type type :
        {
            shader_type::WorldShader,
            shader_type::CarShader,
            shader_type::WATER,
        })
        {
            fog_renderer::apply_parameters(fog_renderer::params::instance, shader_lib::get_effect(type));
        }

        effect::set_current_effect(nullptr);

        renderer::pre_display();

        time_of_day::instance->update_time();

        renderer::update_sun_moon();

        grand_scenery_cull_info culler;

        culler.setup_world_culling();

        if (options::road_reflection_detail)
        {
            reflection_renderer::render(view::instance::views[view_id::player1_reflection], view::instance::views[view_id::player1], culler);
            reflection_renderer::render(view::instance::views[view_id::player2_reflection], view::instance::views[view_id::player2], culler);
        }

        if (options::vehicle_reflection_rate)
        {
            renderer::envmap_calibration = true;

            if (game_flow::manager::instance.current_state == game_flow::state::racing)
            {
                for (const view_id id :
                {
                    view_id::env_z_pos,
                    view_id::env_x_pos,
                    view_id::env_z_neg,
                    view_id::env_x_neg,
                    view_id::env_y_pos,
                    view_id::env_y_neg,
                })
                {
                    env_map_renderer::render(view::instance::views[id], culler);
                }
            }
        }
        else if (renderer::envmap_calibration)
        {
            for (const view_id id :
            {
                view_id::env_z_pos,
                view_id::env_x_pos,
                view_id::env_z_neg,
                view_id::env_x_neg,
                view_id::env_y_pos,
                view_id::env_y_neg,
            })
            {
                renderer::set_render_target(*view::instance::views[id].attached_target, true, color32::clear());
            }

            renderer::envmap_calibration = false;
        }

        world_renderer::render();

        renderer::current_cull_mode = ::D3DCULL_CW;

        directx::set_z_write_enable(true, true);

        rvm_renderer::render(view::instance::views[view_id::player1_rvm], culler);

        renderer::reset_renderer_state();

        main_view_renderer::render(view::instance::views[view_id::player1], culler);

        main_view_renderer::render(view::instance::views[view_id::player2], culler);

        pip_renderer::render(view::instance::views[view_id::player1_pip], culler);

        post_process::apply(post_process::instance, view::instance::views[view_id::player1]);
    }

    void renderer::render_fe()
    {
        BENCHMARK();

        call_function<void(__cdecl*)()>(0x00730CB0)();
    }

    void renderer::wait_render()
    {
        BENCHMARK();

        char data[0x04];

        while (directx::query()->GetData(data, sizeof(data), D3DGETDATA_FLUSH) == S_FALSE)
        {
        }

        directx::query()->Issue(D3DISSUE_END);

        if (directx::device()->Present(nullptr, nullptr, nullptr, nullptr) == D3DERR_DEVICELOST &&
            directx::device()->TestCooperativeLevel() == D3DERR_DEVICENOTRESET)
        {
            renderer::reset();
        }
    }

    void renderer::make_screenshot(const char* name)
    {
        // 0x00710750 (ev_f4732b99..., 0x710750..0x7107BF): format string
        // "%snfscarbon%03d.jpg" at 0x009E890C, mode "rb" at 0x009D9FA8.
        // Uses the EXE's CRT imports; no iteration limit or error checks.
        char buffer[0x104];
        const auto format = reinterpret_cast<const char*>(0x009E890C);
        const auto mode = reinterpret_cast<const char*>(0x009D9FA8);
        const auto sprintf_fn = *reinterpret_cast<std::int32_t(__cdecl**)(char*, const char*, const char*, std::uint32_t)>(0x009C1228);
        const auto fopen_fn = *reinterpret_cast<void*(__cdecl**)(const char*, const char*)>(0x009C1284);

        std::uint32_t index = 0u;
        while (true)
        {
            sprintf_fn(buffer, format, name, index++);
            void* const file = fopen_fn(buffer, mode);
            if (file == nullptr)
            {
                break;
            }
            // The native reads fclose from the IAT on every iteration.
            (*reinterpret_cast<std::int32_t(__cdecl**)(void*)>(0x009C1280))(file);
        }

        // 0x0086B2C0 is JMP [0x009C1568] (D3DXSaveSurfaceToFileA, __stdcall RET 0x14).
        call_function<void(__stdcall*)(const char*, std::uint32_t, void*, void*, void*)>(0x0086B2C0)(
            buffer, 1u, *reinterpret_cast<void**>(0x00AB0900), nullptr, nullptr);
    }

    // 0x007316A0 (ev_7e5cf482..., 0x7316A0..0x731710): this=0x00B1F634,
    // no stack arguments. External helpers 0x00731580/0x0067A650/620/630/640
    // remain native; edge bytes are combined with SETZ/AND on raw bytes.
    void renderer::handle_cursor()
    {
        const std::uintptr_t state = 0x00B1F634u;
        call_function<void(__thiscall*)(void*)>(0x00731580)(reinterpret_cast<void*>(state));

        *reinterpret_cast<std::uint32_t*>(state + 0x1Cu) =
            call_function<std::uint32_t(__cdecl*)()>(0x0067A650)();

        const auto edge = [state](std::uint32_t value, std::uintptr_t prev_offset,
                                  std::uintptr_t rising_offset, std::uintptr_t falling_offset,
                                  bool prev_before_falling)
        {
            const std::uint8_t byte = static_cast<std::uint8_t>(value); // native uses AL only
            const std::uint8_t old = *reinterpret_cast<const std::uint8_t*>(state + prev_offset);
            const std::uint8_t rising = static_cast<std::uint8_t>((old == 0u ? 1u : 0u) & byte);
            const std::uint8_t falling = static_cast<std::uint8_t>((byte == 0u ? 1u : 0u) & old);

            *reinterpret_cast<std::uint8_t*>(state + rising_offset) = rising;
            if (prev_before_falling)
            {
                *reinterpret_cast<std::uint8_t*>(state + prev_offset) = byte;
                *reinterpret_cast<std::uint8_t*>(state + falling_offset) = falling;
            }
            else
            {
                *reinterpret_cast<std::uint8_t*>(state + falling_offset) = falling;
                *reinterpret_cast<std::uint8_t*>(state + prev_offset) = byte;
            }
        };

        edge(call_function<std::uint32_t(__cdecl*)()>(0x0067A620)(), 0x20u, 0x21u, 0x22u, false);
        edge(call_function<std::uint32_t(__cdecl*)()>(0x0067A630)(), 0x23u, 0x24u, 0x25u, false);
        edge(call_function<std::uint32_t(__cdecl*)()>(0x0067A640)(), 0x26u, 0x27u, 0x28u, true);
    }

    void renderer::set_render_target(render_target& target, bool clear, ::D3DCOLOR clear_color)
    {
        world_renderer::render();

        directx::device()->SetRenderTarget(0u, target.d3d_target);
        directx::device()->SetDepthStencilSurface(target.d3d_depth_stencil);

        if (clear)
        {
            if (target.target_id == render_target_id::flailer)
            {
                directx::device()->Clear(0u, nullptr, D3DCLEAR_TARGET, clear_color, 1.0f, 0u);
            }
            else
            {
                directx::device()->Clear(0u, nullptr, D3DCLEAR_TARGET | D3DCLEAR_ZBUFFER | D3DCLEAR_STENCIL, clear_color, 1.0f, 0u);
            }
        }

        ::D3DVIEWPORT9 viewport;

        viewport.Width = target.resolution_x;
        viewport.Height = target.resolution_y;
        viewport.X = 0u;
        viewport.Y = 0u;
        viewport.MinZ = 0.0f;
        viewport.MaxZ = 1.0f;

        directx::device()->SetViewport(&viewport);

        render_target::current = &target;
    }

    bool renderer::reset()
    {
        BENCHMARK();

#if !defined(HYPER_USE_CUSTOM_RENDERER_RESET)
        return SUCCEEDED(call_function<::HRESULT(__cdecl*)()>(0x0072B370)());
#else
        call_function<void(__cdecl*)()>(0x00729A90)();
        
        shader_lib::lose_device();

        renderer::close_render_targets();

        depth_of_field::dtor(depth_of_field::instance);

        screen_effect::dtor(screen_effect::instance);

        fe_renderer::dtor(fe_renderer::instance);
        
        flare_renderer::dtor(flare_renderer::instance);
        
        prelit_pool::dtor(prelit_pool::instance);
        
        post_process::dtor(post_process::instance);
        
        rain_renderer::dtor(rain_renderer::instance);
        
        directx::release_query();

        bool result = renderer::reinit_window_params();

        if (!result)
        {
            return false;
        }
        
        renderer::open_render_targets();

        renderer::init_render_targets();

        post_process::ctor(post_process::instance);

        depth_of_field::ctor(depth_of_field::instance);

        call_function<void(__cdecl*)()>(0x0070FCF0)(); // eInitFEEnvMapPlat

        if (options::visual_treatment || options::motion_blur_enabled || options::road_reflection_detail)
        {
            screen_effect::ctor(screen_effect::instance);
        }

        rain_renderer::ctor(rain_renderer::instance);

        renderer::reset_renderer_state();
        
        directx::create_query(::D3DQUERYTYPE_EVENT);
        
        directx::query()->Issue(D3DISSUE_END);
        
        shader_lib::reconnect_device();
        
        prelit_pool::ctor(prelit_pool::instance);
        
        fe_renderer::ctor(fe_renderer::instance);
        
        flare_renderer::ctor(flare_renderer::instance);

        return true;
#endif
    }

    void renderer::render()
    {
        BENCHMARK();

        shader_lib::reset();

        effect::set_current_effect(nullptr);

        if (renderer::time_of_day_not_inited)
        {
            time_of_day::init();

            renderer::time_of_day_not_inited = false;
        }

        if (renderer::reinit_renderer)
        {
            shader_lib::release();

            shader_lib::create_pool();

            shader_lib::reinit();

            std::uint32_t x, y;

            window::get_resolution(x, y);

            directx::create_d3d_present_params(x, y);

            renderer::reset();

            renderer::reinit_renderer = false;
        }

        view::mode::maybe_change();

        texture::mipmap_strip_count = 3u - options::world_detail;

        if (options::vehicle_reflection_rate)
        {
            renderer::setup_car_env_map();
        }

        renderer::update_headlight_views();

        renderer::update_view_instances();

        renderer::update_render_views();

        shader_lib::set_headlights();

        renderer::reset_renderer_state();

        bool wants_reset = renderer::wants_renderer_reset();

        if (wants_reset)
        {
            wants_reset = !renderer::reset();
        }

        if (wants_reset)
        {
            std::uint32_t ticker = utils::get_ticker();

            while (utils::get_ticker_difference(ticker) < 50.0f)
            {
                ::Sleep(1u);
            }
        }
        else
        {
            renderer::begin_scene();

            renderer::set_render_target(render_target::targets[render_target_id::player], true, color32::clear());

            renderer::current_cull_mode = ::D3DCULL_CW;

            if (movie::instance == nullptr || !movie::instance->is_playing())
            {
                renderer::update_world_lights();

                if (!global::should_exit_game)
                {
                    renderer::reset_renderer_state();
                }

                renderer::render_world();

                world_renderer::render();
            }

            if (photo::mode::instance.get_state() == photo::state::initializing)
            {
                photo::mode::instance.take_photo();
            }

            renderer::render_fe();

            renderer::end_scene();
        }

        if (renderer::take_screenshot)
        {
            renderer::make_screenshot(options::screenshot_directory.pointer());

            renderer::take_screenshot = 0;
        }

        renderer::wait_render();

        renderer::update_animations();

        frame_pool::reset_buffers();

        frame_pool::instance.reset();

        global::frame_counter++;

        world_renderer::reset();

        renderer::handle_cursor();

        gamma::instance->set_brightness_level(options::brightness * 0.01f);

        gamma::instance->set_brightness();
    }
}
