#include <cmath>
#include <hyperlib/global_vars.hpp>
#include <hyperlib/math.hpp>
#include <hyperlib/gameplay/g_race.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/streamer/parameter_map.hpp>
#include <hyperlib/streamer/sections.hpp>
#include <hyperlib/renderer/directx.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/renderer/targets.hpp>
#include <hyperlib/renderer/rain_renderer.hpp>
#include <hyperlib/renderer/flare_renderer.hpp>
#include <hyperlib/renderer/vehicle_render_conn.hpp>
#include <hyperlib/renderer/visual_treatment.hpp>

namespace hyper
{
    namespace
    {
        auto& failed_reservations = *reinterpret_cast<std::uint32_t*>(0x00B42EF8);
        auto& native_flare_mask = *reinterpret_cast<std::uint32_t*>(0x00B42F00);
        auto& blink_states = *reinterpret_cast<std::uint32_t(*)[4]>(0x00B42F08);
        auto& blink_times = *reinterpret_cast<float(*)[4]>(0x00B4CF98);
        constexpr float blink_periods[] { 0.5f, 0.4f, 0.45f, 0.33f };
        const auto& filter_pool_flares = *reinterpret_cast<const std::uint32_t*>(0x00A6C08C);
        const auto& generic_2_enabled = *reinterpret_cast<const std::uint32_t*>(0x00B42F04);

        // 0x0074D330 / 0x0074D3A1 (ev_d6fa73188b0f962dc38eff3c96e45084049379e68e9d786ff0e9a67eef684aea):
        // reflection-flare extend factor written by native before param_2/param_3 gate and early returns.
        auto& reflection_extend_flare_factor = *reinterpret_cast<float*>(0x00A6B984);

        // 0x0074D330 / 0x74DB52,0x74DB70,0x74DB83 (ev_d6fa73188b0f962dc38eff3c96e45084049379e68e9d786ff0e9a67eef684aea):
        // Native stores effective intensity in DAT_00B42E80: initial param_4 at 0x74DB52, then pow(dot,params->power)
        // result at 0x74DB70 when flags&4, clamped to 1.0f at 0x74DB83; later size/color reads use 0x00B42E80 (16 xrefs, 3 writes).
        auto& flare_intensity = *reinterpret_cast<float*>(0x00B42E80);
    }

    std::uint32_t flare_renderer::flare_texture_keys_[5] {
        hashing::bin_const("HEADLIGHTFLAREINNER"),
        hashing::bin_const("HEADLIGHTFLAREOUTER"),
        hashing::bin_const("HEADLIGHTGLOW"),
        hashing::bin_const("HEADLIGHTCATSEYE"),
        hashing::bin_const("LAMPPOSTFLARE"),
    };

    array<flare::params*, static_cast<size_t>(flare::type::count) * 2u> flare_renderer::flare_params_(0x00A6BF88);

    bitset<static_cast<size_t>(view_id::count)> flare_renderer::view_to_flare_({
        static_cast<size_t>(view_id::player1),
        static_cast<size_t>(view_id::player2),
        static_cast<size_t>(view_id::player1_rvm),
        static_cast<size_t>(view_id::player1_reflection),
        static_cast<size_t>(view_id::player2_reflection),
        static_cast<size_t>(view_id::env_z_pos),
        static_cast<size_t>(view_id::env_x_pos),
        static_cast<size_t>(view_id::env_z_neg),
        static_cast<size_t>(view_id::env_x_neg),
        static_cast<size_t>(view_id::env_y_pos),
        static_cast<size_t>(view_id::env_y_neg),
    });

    flare_renderer::flare_renderer(std::uint32_t max_flares) : poly_manager<flare_vertex>(max_flares)
    {
        this->pool_locked_ = false;
        this->texture_page_ = texture::get_texture_info(hashing::bin_const("FLARE_TEXTURE_PAGE"), true, false);
        this->streak_flares_texture_ = texture::get_texture_info(hashing::bin_const("STREAKFLARES_I"), true, false);
        
        if (this->texture_page_ != nullptr)
        {
            this->texture_page_->pinfo->state.colour_write_alpha = false;
        }
    }

    void flare_renderer::commit(const vector3& position, std::uint32_t texture_key, flare::type type, color32 color, float horizontal_scale, float vertical_scale, float degree_angle)
    {
        poly* rect = this->allocate();

        if (rect != nullptr)
        {
            float radian_angle = degree_angle * 0.017453292f;

            float brightness = (type == flare::type::lamppost || type >= flare::type::blinking_amber) ? 1.0f : 0.0f;

            const texture::page_range* range = texture::get_texture_page_range(texture_key, -1);

            rect->vertices[0].position = position;
            rect->vertices[1].position = position;
            rect->vertices[2].position = position;
            rect->vertices[3].position = position;

            rect->vertices[0].color = color;
            rect->vertices[1].color = color;
            rect->vertices[2].color = color;
            rect->vertices[3].color = color;

            rect->vertices[0].uv.x = range->u0;
            rect->vertices[1].uv.x = range->u1;
            rect->vertices[2].uv.x = range->u1;
            rect->vertices[3].uv.x = range->u0;

            rect->vertices[0].uv.y = range->v0;
            rect->vertices[1].uv.y = range->v0;
            rect->vertices[2].uv.y = range->v1;
            rect->vertices[3].uv.y = range->v1;

            rect->vertices[0].vector.x = -horizontal_scale;
            rect->vertices[1].vector.x = +horizontal_scale;
            rect->vertices[2].vector.x = +horizontal_scale;
            rect->vertices[3].vector.x = -horizontal_scale;

            rect->vertices[0].vector.y = +vertical_scale;
            rect->vertices[1].vector.y = +vertical_scale;
            rect->vertices[2].vector.y = -vertical_scale;
            rect->vertices[3].vector.y = -vertical_scale;

            rect->vertices[0].vector.z = radian_angle;
            rect->vertices[1].vector.z = radian_angle;
            rect->vertices[2].vector.z = radian_angle;
            rect->vertices[3].vector.z = radian_angle;

            rect->vertices[0].vector.w = brightness;
            rect->vertices[1].vector.w = brightness;
            rect->vertices[2].vector.w = brightness;
            rect->vertices[3].vector.w = brightness;

            rect->vertices[0].adder = 0.0f;
            rect->vertices[1].adder = 0.0f;
            rect->vertices[2].adder = 0.0f;
            rect->vertices[3].adder = 0.0f;
        }
    }

    void flare_renderer::ctor(flare_renderer& renderer)
    {
        new (&renderer) flare_renderer(0x80u); // by default, flare pool is initialized to 0x80 flares
    }

    void flare_renderer::dtor(flare_renderer& renderer)
    {
        renderer.~flare_renderer();
    }

    auto flare_renderer::create_flare_view_mask(view_id id) -> std::uint32_t
    {
        std::uint32_t mask = 1u << static_cast<std::uint32_t>(id);

        if (id == view_id::player1)
        {
            mask |= (1u << static_cast<std::uint32_t>(view_id::player1_reflection)) |
                    (1u << static_cast<std::uint32_t>(view_id::player1_glow));
        }
        else if (id == view_id::player2)
        {
            mask |= (1u << static_cast<std::uint32_t>(view_id::player2_reflection)) |
                    (1u << static_cast<std::uint32_t>(view_id::player2_glow));
        }

        return mask;
    }

    bool flare_renderer::can_render_flares_in_view(view_id id)
    {
        return flare_renderer::view_to_flare_.get(id);
    }

    bool flare_renderer::is_friend_flare_view_already_committed(view_id id)
    {
        // 0x0073A2F0 (ev_4a07a5b3..., __cdecl): DAT_00B42F00 |= 1 << CL,
        // then for id=player1 (1) tests bit 0x10 (player1_reflection=4),
        // for id=player2 (2) bit 0x20 (player2_reflection=5), and for
        // id=4/5 (both reflections) bit 0x02 (player1=1).
        const std::uint32_t bit = 1u << (static_cast<std::uint8_t>(id) & 0x1Fu);
        const std::uint32_t mask = native_flare_mask | bit;
        native_flare_mask = mask;

        switch (id)
        {
            case view_id::player1:
                return (mask & 0x10u) != 0u;

            case view_id::player2:
                return (mask & 0x20u) != 0u;

            case view_id::player1_reflection:
            case view_id::player2_reflection:
                // 0x0073A32C tests the first player's bit for both reflection views.
                return (mask & 0x02u) != 0u;

            default:
                return false;
        }
    }

    // 0x0073A120: CMP ECX,0x12C / JNZ rejects only an exact count of 300 before
    // writing the mask and returning the slot at 0x00B43830 + count*0x30. Any other
    // value, including a corrupted count above 300, writes at that index; the raw
    // address arithmetic below preserves that path instead of clamping to the pool.
    auto flare_renderer::get_next_flare(std::uint32_t mask) -> flare::instance*
    {
        std::uint32_t& count = flare_renderer::active_flare_count_;

        if (count == 300u)
        {
            ++failed_reservations;
            return nullptr;
        }

        reinterpret_cast<std::uint32_t*>(0x00B42988)[count] = mask;

        auto* const slot = reinterpret_cast<flare::instance*>(0x00B43830) + count;
        ++count;
        return slot;
    }

    void flare_renderer::remove_current_flare()
    {
        --flare_renderer::active_flare_count_;
    }

    // 0x0073A170 (ev_c2b9b60e..., 0x73A170..0x73A1DF): one-shot guard at
    // 0x00B4CF94, five key bindings through 0x0055DF50, then only five fields
    // of each 0x30-byte slot in [0x00B43830, 0x00B47070). Other slot bytes are
    // untouched, as in the original.
    void flare_renderer::init()
    {
        auto& inited = *reinterpret_cast<std::uint32_t*>(0x00B4CF94);
        if (inited != 0u)
        {
            return;
        }

        inited = 1u;

        for (std::uintptr_t i = 0u; i < 5u; ++i)
        {
            const std::uint32_t key = *reinterpret_cast<const std::uint32_t*>(0x00A6B990 + i * 4u);
            call_function<void(__thiscall*)(void*, std::uint32_t)>(0x0055DF50)(
                reinterpret_cast<void*>(0x00B4BD10 + i * 0x10u), key);
        }

        for (std::uintptr_t slot = 0x00B43830u; slot < 0x00B47070u; slot += 0x30u)
        {
            *reinterpret_cast<std::uint8_t*>(slot + 0x2Du) = 0u;
            *reinterpret_cast<std::uint32_t*>(slot + 0x20u) = 0u;
            *reinterpret_cast<std::uint32_t*>(slot + 0x24u) = 0u;
            *reinterpret_cast<std::uint32_t*>(slot + 0x28u) = 0xBF800000u; // -1.0f
            *reinterpret_cast<std::uint32_t*>(slot + 0x1Cu) = 0x4479C000u; // 999.0f
        }
    }

    // 0x0073A1F0: adds the float delta 0x00A996F8 to the four blink timers 0x00B4CF98..0x00B4CFA4
    // with x87 FLD/FADD/FST, flips the matching channel 0x00B42F08..0x00B42F14 (NOT) and clears the
    // timer only when FCOMP reports ordered greater than the period. TEST AH,0x41/JNZ also skips
    // equal, less and unordered (NaN) results. The first channel compares the extended sum; the
    // other three reload the rounded float (FSTP + FLD) before FCOMP. Finally clears the failed
    // reservation counter (0x00B42EF8) and the native counter/mask (0x00B42EFC/0x00B42F00).
    // Evidence: ev_c0439a85fec94b1e2a60afbefe915cdb1f8aff7fd355d0d5d9c83db396e0b598 (instructions
    // 0x73A1F0..0x73A2EB, 252 bytes, caller 0x73A3B0); thresholds 0.5f/0.4f/0.45f/0.33f.
    // The failed counter, reservation count and native mask are the native globals
    // 0x00B42EF8/0x00B42EFC/0x00B42F00 (the same mask is used by 0x0073A2F0).
    // MSVC long double uses binary64,
    // including on x86. Native x87 precision, generated instructions, bit-exact match and
    // in-game behavior were not verified. No hook at 0x0073A1F0 beyond the project reset detour.
    void flare_renderer::reset()
    {
        // 0x0073A1F0 stores all four sums before it toggles any channel.
        // Only channel zero keeps the original sum for the threshold comparison.
        const long double first_elapsed = static_cast<long double>(blink_times[0]) + global::world_time_elapsed;
        blink_times[0] = static_cast<float>(first_elapsed);
        for (std::size_t i = 1; i < std::size(blink_times); ++i)
        {
            blink_times[i] += global::world_time_elapsed;
        }

        for (std::size_t i = 0; i < std::size(blink_times); ++i)
        {
            const long double compared = i == 0 ? first_elapsed : blink_times[i];
            if (compared > static_cast<long double>(blink_periods[i]))
            {
                blink_times[i] = 0.0f;
                blink_states[i] = ~blink_states[i];
            }
        }

        failed_reservations = 0u;
        flare_renderer::active_flare_count_ = 0u;
        native_flare_mask = 0u;
    }

    namespace
    {
        bool passes_flare_filter(flare::type type)
        {
            if (filter_pool_flares == 0u)
            {
                return true;
            }

            if (type == flare::type::generic_2)
            {
                return generic_2_enabled != 0u;
            }
            if (type != flare::type::catseye_red)
            {
                return true;
            }

            // Each native mode query expects a race instance. Pursuit is queried independently.
            const bool drift = g_race::status::is_drift();
            const bool checkpoint = g_race::status::is_checkpoint();
            const bool racing = g_race::status::is_racing();
            return g_race::status::is_in_pursuit() || (racing && !checkpoint && !drift);
        }
    }

    void flare_renderer::submit_pool_flares(const view::instance& view)
    {
        BENCHMARK();

        if (flare_renderer::flare_pool_off)
        {
            return;
        }

        const view_id id = view.id;
        const auto mask = 1u << static_cast<std::uint32_t>(id);
        const bool glow = id == view_id::player1_glow || id == view_id::player2_glow;
        const auto& velocity = view.camera->velocity_key.position;
        const double x = velocity.x;
        const double y = velocity.y;
        const double z = velocity.z;
        const float speed_scale = static_cast<float>((std::sqrt(x * x + y * y + z * z) - 30.0) * 0.02f);
        const float scaling = speed_scale > 0.0f ? math::min(speed_scale, 1.0f) : 0.0f;
        const float horiz_scaling = scaling * scaling;

        for (std::uint32_t i = 0u; i < flare_renderer::active_flare_count_; ++i)
        {
            flare::instance& flare = flare_renderer::flare_pool_[i];

            bool can_render = true;

            switch (flare.type)
            {
                case flare::type::catseye_red:
                case flare::type::catseye_orange:
                    can_render = !glow;
                    break;

                case flare::type::blinking_red:
                    can_render = !glow && blink_states[0] != 0u;
                    break;

                case flare::type::blinking_green:
                    can_render = !glow && blink_states[2] != 0u;
                    break;

                case flare::type::blinking_amber:
                case flare::type::generic_8:
                {
                    const auto phase = std::abs(math::truncate_to_int32(flare.position.x) % 4);
                    can_render = !glow && blink_states[phase] != 0u;
                    break;
                }
            }

            if (!can_render || !passes_flare_filter(flare.type))
            {
                continue;
            }

            const float intensity = flare.type == flare::type::sun_flare ? view::instance::views[view_id::player1].get_flare_intensity() : 1.0f;
            if ((flare_renderer::flare_bits_[i] & mask) != 0)
            {
                switch (id)
                {
                    case view_id::player1_rvm:
                    case view_id::env_z_pos:
                    case view_id::env_x_pos:
                    case view_id::env_z_neg:
                    case view_id::env_x_neg:
                    case view_id::env_y_pos:
                    case view_id::env_y_neg:
                        flare_renderer::submit_flare(view, flare, &matrix4x4::identity(), intensity, flare::reflection::none, flare::render::env, horiz_scaling, 0.0f, flare.tint, 1.0f);
                        break;

                    case view_id::player1_reflection:
                    case view_id::player2_reflection:
                        flare_renderer::submit_flare(view, flare, &matrix4x4::identity(), intensity, flare::reflection::fast, flare::render::refl, horiz_scaling, 0.0f, flare.tint, 1.0f);
                        break;

                    default:
                        flare_renderer::submit_flare(view, flare, &matrix4x4::identity(), 1.0f, flare::reflection::none, flare::render::norm, horiz_scaling, 0.0f, flare.tint, 1.0f);
                        break;
                }
            }
        }
    }

    void flare_renderer::submit_world_flares(const view::instance& view, flare::render type)
    {
        BENCHMARK();

        if (flare_renderer::draw_light_flares && game_flow::manager::instance.current_state == game_flow::state::racing)
        {
            if (const visible_section::drivable* section = visible_section::manager::instance.get_drivable_section(view.camera->current_key.position.as_vector3()))
            {
                for (std::uint32_t i = 0u; i < section->visible_section_count; ++i)
                {
                    if (const visible_section::user_info* info = visible_section::manager::instance.user_infos[section->visible_sections[i]])
                    {
                        if (flare::pack* flares = info->flares)
                        {
                            if (view.get_visible_state_sb(flares->bbox_min.as_vector3(), flares->bbox_max.as_vector3(), nullptr) != visible_state::outside)
                            {
                                for (flare::instance* flare = flares->flare_list.begin(); flare != flares->flare_list.end(); flare = flare->next())
                                {
                                    flare_renderer::submit_flare(view, *flare, &matrix4x4::identity(), 1.0f, flare::reflection::none, type, 1.0f, 0.0f, color32::clear(), 1.0f);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    void flare_renderer::submit_car_flares(const view::instance& view, bool reflection)
    {
        vehicle_render_conn::render_flares(view, reflection, 0u);
    }

    // 0x0074D330 (ev_d6fa73188b0f962dc38eff3c96e45084049379e68e9d786ff0e9a67eef684aea): native returns 0/1 (1 only at 0x74E129);
    // callers 0x74E230/0x750AAA/0x7CC641 ignore EAX (read_function_instructions), so void + retn detour is ABI-safe.
    void flare_renderer::submit_flare(const view::instance& view, flare::instance& flare, const matrix4x4* local_world, float intensity_scale, flare::reflection refl_type, flare::render render_type, float horizontal_flare_scale, float reflection_override, color32 color_override, float size_scale)
    {
        BENCHMARK();

        if (flare_renderer::draw_light_flares)
        {
            float dampness = 0.0f;

            const rain* rain = view.rain;

            if (rain != nullptr)
            {
                dampness = rain->road_dampness;
            }

            float extend_factor = 0.0f;

            if (render_type == flare::render::refl)
            {
                extend_factor = (10.0f - 1.2f) * dampness + 1.2f;

                // 0x0074D3A1 (ev_d6fa73188b0f962dc38eff3c96e45084049379e68e9d786ff0e9a67eef684aea):
                // Native stores DAT_00A6B984 = (DAT_00A6B98C-DAT_00A6B988)*dampness + DAT_00A6B988 before param_2/param_3 gate.
                reflection_extend_flare_factor = extend_factor;
            }

            view_id id = view.id;

            const camera* camera = view.camera;
            if (camera == nullptr)
            {
                // 0x0074D3A1..0x0074D3EE (ev_d6fa73188b0f962dc38eff3c96e45084049379e68e9d786ff0e9a67eef684aea):
                // Native loads camera from view+0x40 and dereferences it before the flare/world gate (crashing on null);
                // the project takes a defensive early return before its first camera dereference.
                return;
            }

            // Native submissions require a transform. World-space callers pass identity.
            if (!local_world)
            {
                return;
            }

            flare::type type = flare.type;
            flare::flags flag = flare.flags;

            vector3 position(flare.position);
            vector3 direction(flare.direction);

            math::transform_point(*local_world, position);

            if (id == view_id::player1_reflection || id == view_id::player2_reflection)
            {
                if (reflection_override == 0.0f)
                {
                    if (flare.reflect_pos_z == 999.0f || refl_type == flare::reflection::topo)
                    {
                        if (camera->current_key.position.z - 10.0f > position.z)
                        {
                            return;
                        }

                        if (game_flow::manager::instance.current_state == game_flow::state::racing)
                        {
                            float height = 0.0f;

                            vector3 real3d_pos(position);

                            space_settings space(space_axis::ny, space_axis::pz, space_axis::px);

                            space.swap(real3d_pos);

                            collision::manager caster(0u, 3u);

                            // 0x0074D4CF calls 0x00816DF0 (ev_e4971c556da8bd20b79a75eae91ece0745397116e6792c328d74342c4470a079, RET 0xC, writes *param_2);
                            // native ignores 0x00816DF0 result and uses *param_2 unconditionally; project returns on failure (conscious divergence).
                            if (!caster.get_world_height_at_point_rigorous(real3d_pos, height, nullptr))
                            {
                                return;
                            }

                            flare.reflect_pos_z = height + height - position.z; // reflect relative to road
                        }
                        else
                        {
                            flare.reflect_pos_z = position.z;
                        }
                    }
                }
                else
                {
                    if (camera->current_key.position.z - 10.0f > position.z)
                    {
                        return;
                    }

                    flare.reflect_pos_z = reflection_override - (position.z - reflection_override);
                }
            }

            if (render_type == flare::render::refl)
            {
                if (flare.reflect_pos_z == 999.0f || flare.reflect_pos_z == 9999.0f)
                {
                    return;
                }

                position.z = flare.reflect_pos_z;
                
                math::flip_sign(direction.z);

                bounds bbox(position, extend_factor);

                if (view.get_visible_state_sb(bbox) == visible_state::outside)
                {
                    return;
                }
            }
            else
            {
                if (render_type == flare::render::env)
                {
                    bounds bbox(position, 2.0f);

                    if (view.get_visible_state_sb(bbox) == visible_state::outside)
                    {
                        return;
                    }
                }
                else
                {
                    if (view.get_visible_state_sb(position, nullptr) == visible_state::outside)
                    {
                        return;
                    }
                }
            }

            if ((type >= flare::type::catseye_orange && type <= flare::type::catseye_blue) ||
                (type >= flare::type::generic_1 && type <= flare::type::generic_7) ||
                (type == flare::type::generic_9))
            {
                if (id != view_id::player1 && id != view_id::player2)
                {
                    return;
                }

                camera_mover* mover = view.get_camera_mover();

                if (mover != nullptr)
                {
                    const camera_anchor* anchor = mover->get_anchor();

                    if (anchor != nullptr)
                    {
                        // 0x74D755..0x74D76D / 0x0046F760: native uses math::normalize_direction (zero length -> (1,0,0)), not zero vector.
                        vector3 to_flare_dir = math::normalize_direction(flare.position - anchor->position);

                        float dot_product = vector3::dot(to_flare_dir, anchor->rotation.row(0u).as_vector3());

                        const float rain_in_headlights = 0.96f;

                        if (dot_product < rain_in_headlights)
                        {
                            return;
                        }

                        float mul_1st = (dot_product - rain_in_headlights) / (1.0f - rain_in_headlights);

                        float mul_2nd = math::max(vector3::dot(camera->current_key.direction.as_vector3(), anchor->rotation.row(0u).as_vector3()), 0.0f);

                        intensity_scale = mul_1st * mul_2nd;
                    }
                }
            }

            vector3 to_camera_dir = (camera->current_key.position.as_vector3() - position);

            float to_camera_dist2 = to_camera_dir.sqr_magnitude();

            float min_dist = 30000.0f;
            float max_dist = 40000.0f;

            if (render_type == flare::render::env)
            {
                min_dist = 7000.0f;
                max_dist = 10000.0f;

                intensity_scale *= 1.5f;
                size_scale *= 2.0f;
            }

            if (to_camera_dist2 <= max_dist)
            {
                float alpha_factor = 1.0f;

                if (min_dist < to_camera_dist2)
                {
                    alpha_factor -= (to_camera_dist2 - min_dist) / (max_dist - min_dist);
                }

                math::transform_vector(*local_world, direction);

                // 0x74D8E0..0x74D8EA / 0x0046F760: native returns (1,0,0) for zero-length input.
                to_camera_dir = math::normalize_direction(to_camera_dir);

                float dot_product = vector3::dot(direction, to_camera_dir);

                if ((flag & flare::flags::bi_directional) != 0)
                {
                    dot_product = ::fabs(dot_product);
                }
                else
                {
                    dot_product = math::max(dot_product, 0.0f);
                }

                float pixelation = view.pixelation;

                if (id == view_id::player1 || id == view_id::player2)
                {
                    pixelation = 360.0f;
                }

                vector3 world_pos(position);

                const matrix4x4& camera_trs = camera->current_key.view_matrix;

                math::transform_point(camera_trs, world_pos);

                float flare_pixels = (1.0f / pixelation) * world_pos.z;

                for (std::uint32_t i = 0u; i < 2u; ++i)
                {
                    const flare::params* params = flare_renderer::flare_params_[static_cast<std::uint32_t>(type) * 2u + i];

                    if (params != nullptr)
                    {
                        vector3 camera_right;
                        vector3 camera_up;
                        vector3 camera_forward;

                        camera_trs.column(0u, camera_right);
                        camera_trs.column(1u, camera_up);
                        camera_trs.column(2u, camera_forward);

                        const auto tex_id = render_type == flare::render::refl ? 2u : params->texture_id;
                        if (tex_id >= sizeof(flare_texture_keys_) / sizeof(flare_texture_keys_[0]))
                        {
                            continue;
                        }

                        // 0x0074DB43 checks the resolved texture. Our pool init replaces the
                        // native binding table, so resolve the resource without a default.
                        const auto* resource = texture::get_texture_info(flare_texture_keys_[tex_id], false, false);
                        if (!resource)
                        {
                            continue;
                        }

                        float intensity = intensity_scale;

                        // 0x74DB57: native tests flags & 4 (uni_directional) only; flags & 1 (bi_directional) is fabs(dot) at 0x74D985.
                        if ((flag & flare::flags::uni_directional) != 0)
                        {
                            intensity *= ::pow(dot_product, params->power);

                            intensity = math::min(intensity, 1.0f);
                        }

                        // 0x74DB52/0x74DB70/0x74DB83 (ev_d6fa73188b0f962dc38eff3c96e45084049379e68e9d786ff0e9a67eef684aea): write effective intensity to 0x00B42E80 before size/color reads.
                        flare_intensity = intensity;

                        float flare_size = math::lerp(params->min_size, params->max_size, intensity);

                        if (flare_size > 0.0f)
                        {
                            const void* nis_instance = *reinterpret_cast<const void**>(0x00B4D964);

                            vector3 true_flare_pos;

                            if (nis_instance == nullptr)
                            {
                                true_flare_pos = position + to_camera_dir * params->z_bias;
                            }
                            else
                            {
                                true_flare_pos = position + to_camera_dir * (params->z_bias * 0.5f); // for NIS half z offset
                            }

                            flare_size *= math::clamp(flare_pixels, params->min_scale, params->max_scale) * size_scale;

                            color32 flare_color;

                            if (color_override == color32::clear())
                            {
                                // 0x74DCE7/0x74DEE7: native reads/writes RGBA in natural channel order (no R/B swap).
                                color float_color;

                                if ((type == flare::type::lamppost || type == flare::type::generic_10) && parameter_map::accessor::flare_override_accessor.layer != nullptr)
                                {
                                    parameter_map::accessor::flare_override_accessor.capture_data(true_flare_pos.x, true_flare_pos.y);

                                    float_color.r = parameter_map::accessor::flare_override_accessor.get_float(0u) * intensity;
                                    float_color.g = parameter_map::accessor::flare_override_accessor.get_float(1u) * intensity;
                                    float_color.b = parameter_map::accessor::flare_override_accessor.get_float(2u) * intensity;
                                    float_color.a = parameter_map::accessor::flare_override_accessor.get_float(3u) * intensity * alpha_factor;

                                    // 0x74DCD4: native tests the R channel ([ESP+0x1c]) for override fallback.
                                    if (float_color.r < 0.0f)
                                    {
                                        float_color.r = params->max_colour.r * intensity;
                                        float_color.g = params->max_colour.g * intensity;
                                        float_color.b = params->max_colour.b * intensity;
                                        float_color.a = params->max_colour.a * intensity * alpha_factor;
                                    }
                                }
                                else
                                {
                                    float_color.r = params->max_colour.r * intensity;
                                    float_color.g = params->max_colour.g * intensity;
                                    float_color.b = params->max_colour.b * intensity;
                                    float_color.a = params->max_colour.a * intensity * alpha_factor;
                                }

                                flare_color.r = static_cast<std::uint8_t>(math::min(float_color.r + float_color.r, 255.0f));
                                flare_color.g = static_cast<std::uint8_t>(math::min(float_color.g + float_color.g, 255.0f));
                                flare_color.b = static_cast<std::uint8_t>(math::min(float_color.b + float_color.b, 255.0f));
                                flare_color.a = static_cast<std::uint8_t>(math::min(float_color.a + float_color.a, 255.0f));
                            }
                            else
                            {
                                flare_color.r = color_override.r;
                                flare_color.g = color_override.g;
                                flare_color.b = color_override.b;
                                flare_color.a = static_cast<std::uint8_t>(math::min(params->max_colour.a * intensity * alpha_factor * 2.0f, 255.0f));
                            }

                            float degree_angle = 0.0f;

                            if (render_type == flare::render::norm)
                            {
                                vector3 screen_pos;

                                view.get_screen_position(true_flare_pos, screen_pos);

                                degree_angle = screen_pos.x / static_cast<float>(directx::resolution_x) * 240.0f;
                            }

                            float horizontal_scale = flare_size;
                            float vertical_scale = flare_size;

                            if (render_type == flare::render::refl)
                            {
                                if (flare.position.z - flare.reflect_pos_z >= 4.0f)
                                {
                                    vertical_scale *= extend_factor;
                                }
                                else
                                {
                                    vertical_scale *= extend_factor * 0.5f;
                                }
                            }

                            // 0x00749D00 (ev_506428146a6cc4310d00cd1e6b8103b201dd084af21ecc40f9b194141be0b3e0, THIS=0x00B4CF28, 8 stack args):
                            // writes 4 vertices stride 0xB0; brightness `(type==13 || type>16)` matches (lamppost || >=blinking_amber),
                            // 0x009C9DFC=0.017453292f matches degree_angle*0.017453292f. Correspondence by these invariants; byte-level pool format not proven.
                            flare_renderer::instance.commit(true_flare_pos, resource->key, type, flare_color, horizontal_scale, vertical_scale, degree_angle);
                        }
                    }
                }
            }
        }
    }

    void flare_renderer::render(const render_view& view, bool render_streaks)
    {
        directx::set_z_write_enable(false, true);

        effect_particles& particles = *effect_particles::instance;

        particles.set_transforms(matrix4x4::identity(), view, false);

        vector4 base_alpha_ref(1.0f, 0.0f, 0.0f, 0.0f);

        if (motion_blur_render_target::d3d_texture != nullptr && (view.id == view_id::player1 || view.id == view_id::player2))
        {
            base_alpha_ref.x = 0.0f; // flares: x is used to disable fuzzz if 1.0f; if 0.0f then fuzzz is used (player view only)
        }

        particles.set_current_pass(0u, "flares", false);

        particles.set_vector(effect::parameter_type::cvBaseAlphaRef, base_alpha_ref);

        poly_manager<flare_vertex>::render(particles, nullptr);

        particles.finalize();

        if (render_streaks)
        {
            // streak_flares:
            //   - x is 'camera speed interpolator' (based on camera direction?)
            //   - y is 'camera speed' (gradient.y), obtained from visual_treatment
            //   - z is 'streak texture V coordinate', calculated based on FPS
            //   - w is 'NOS amount' (technically it's just z but with const float adder)

            base_alpha_ref.x = 1.0f;
            base_alpha_ref.y = visual_treatment::instance->gradient.y;
            base_alpha_ref.z = static_cast<std::int32_t>(::fmodf(15.0f * utils::get_world_time(), 6.0f)) * 0.125f;
            base_alpha_ref.w = base_alpha_ref.z + 0.1171875f;

            particles.set_current_pass(0u, "streak_flares", false);

            particles.set_matrix(effect::parameter_type::cmPrevWorldViewProj, view.view_projection_matrix);

            particles.set_vector(effect::parameter_type::cvBaseAlphaRef, base_alpha_ref);

            poly_manager<flare_vertex>::render(particles, this->streak_flares_texture_);

            particles.finalize();
        }

        directx::set_z_write_enable(true, true);
    }
}
