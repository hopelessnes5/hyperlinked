#include <cmath>
#include <cstring>
#include <hyperlib/global_vars.hpp>
#include <hyperlib/assets/flares.hpp>
#include <hyperlib/assets/scenery.hpp>
#include <hyperlib/memory/frame_pool.hpp>
#include <hyperlib/streamer/sections.hpp>
#include <hyperlib/gameplay/g_race.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/renderer/targets.hpp>
#include <hyperlib/renderer/culling.hpp>
#include <hyperlib/renderer/renderer.hpp>
#include <hyperlib/renderer/rain_renderer.hpp>
#include <hyperlib/renderer/flare_renderer.hpp>
#include <hyperlib/renderer/light_renderer.hpp>
#include <hyperlib/renderer/world_renderer.hpp>

namespace hyper
{
    void grand_scenery_cull_info::setup_scenery_cull_info(view::instance& view, instance_flags flags)
    {
        BENCHMARK();

        view_mode mode = view::mode::current();

        scenery_cull_info& cull_info = this->scenery_cull_infos[this->cull_info_count++];

        flags |= instance_flags::exclude_disable_rendering | instance_flags::exclude_group_disable;

        switch (view.id)
        {
            case view_id::player1:
            case view_id::player2:
                flags |= instance_flags::enable_wind | instance_flags::exclude_main_view;
                break;

            case view_id::player1_rvm:
                flags |= instance_flags::include_rear_view | instance_flags::environment_map;
                break;

            case view_id::player1_pip:
                flags |= instance_flags::include_rear_view;
                break;

            case view_id::player1_reflection:
            case view_id::player2_reflection:
                flags |= instance_flags::include_reflection_ng | instance_flags::reflection | instance_flags::include_reflection;
                break;

            case view_id::player1_shadowmap:
            case view_id::player2_shadowmap:
                flags |= instance_flags::enable_wind | instance_flags::envmap_shadow;
                break;

            case view_id::env_x_pos:
            case view_id::env_x_neg:
            case view_id::env_y_pos:
            case view_id::env_y_neg:
            case view_id::env_z_pos:
            case view_id::env_z_neg:
                flags |= instance_flags::include_reflection_ng | instance_flags::include_reflection | instance_flags::envmap_shadow | instance_flags::environment_map;
                break;
        }

        if (mode == view_mode::two_h || mode == view_mode::two_v)
        {
            flags |= instance_flags::exclude_split_screen;
        }

        if (g_race::status::is_racing())
        {
            flags |= instance_flags::exclude_racing;
        }
        else
        {
            flags |= instance_flags::exclude_freeroam;
        }

        cull_info.view = &view;
        cull_info.flags = flags;
    }

    void grand_scenery_cull_info::setup_world_culling()
    {
        BENCHMARK();

        this->cull_info_count = 0u;

        game_flow::state state = game_flow::manager::instance.current_state;

        if (world_renderer::draw_world && state != game_flow::state::loading_region && state != game_flow::state::loading_track)
        {
            for (view_id i = view_id::player1; i <= view_id::player1_rvm; ++i)
            {
                view::instance& current = view::instance::views[i];

                if (current.active && current.attached_target->active)
                {
                    this->setup_scenery_cull_info(current, static_cast<instance_flags>(0u));
                }
            }

            for (view_id i = view_id::env_z_pos; i <= view_id::env_y_neg; ++i)
            {
                view::instance& current = view::instance::views[i];

                if (current.active && current.attached_target->active)
                {
                    if (options::shadow_detail >= 2u)
                    {
                        this->setup_scenery_cull_info(current, instance_flags::environment_map);
                    }
                    else
                    {
                        this->setup_scenery_cull_info(current, instance_flags::environment_map | instance_flags::envmap_shadow);
                    }
                }
            }

            view::instance& reflection = view::instance::views[view_id::player1_reflection];

            if (options::road_reflection_detail && reflection.rain->road_dampness >= 0.01f && reflection.active && reflection.attached_target->active)
            {
                this->setup_scenery_cull_info(reflection, static_cast<instance_flags>(0u));
            }

            view::instance& pip = view::instance::views[view_id::player1_pip];

            if (pip.active && pip.attached_target->active)
            {
                this->setup_scenery_cull_info(pip, static_cast<instance_flags>(0u));
            }

            this->do_culling();
        }
    }

    namespace
    {
        // Native submission statistics: ten model counts at 0x00B42960 and ten
        // polygon sums at 0x00B42E48, indexed by the view group.
        auto& submission_models = *reinterpret_cast<std::uint32_t(*)[10]>(0x00B42960);
        auto& submission_polygons = *reinterpret_cast<std::uint32_t(*)[10]>(0x00B42E48);

        void count_scenery_submission(view_id id, const geometry::model& model)
        {
            if (model.solid == nullptr)
            {
                return;
            }

            // Native statistics group both players together and all six cube faces together.
            std::uint32_t group = 4u;
            if (id >= view_id::env_z_pos && id <= view_id::env_y_neg)
            {
                group = 3u;
            }
            else if (id == view_id::player1_reflection || id == view_id::player2_reflection)
            {
                group = 5u;
            }
            else if (id == view_id::player1_rvm)
            {
                group = 6u;
            }

            ++submission_models[group];
            submission_polygons[group] += static_cast<std::uint32_t>(static_cast<std::int16_t>(model.solid->poly_count));
        }
    }

    void reset_submission_counts()
    {
        // 0x0073A4E0 (ev_1906e425...): xor eax,eax and twenty unrolled dword
        // stores; no caller exists in NFSC.exe.
        for (std::size_t i = 0u; i < 10u; ++i)
        {
            submission_models[i] = 0u;
            submission_polygons[i] = 0u;
        }
    }

    auto get_submission_model_count(std::uint32_t group) -> std::uint32_t
    {
        // 0x0073A560: MOV EAX,[ESP+4]; MOV EAX,[EAX*4+0x00B42960]; RET.
        // The original does not check the index.
        return submission_models[group];
    }

    auto get_submission_polygon_count(std::uint32_t group) -> std::uint32_t
    {
        // 0x0073A550: MOV EAX,[ESP+4]; MOV EAX,[EAX*4+0x00B42E48]; RET.
        // The original does not check the index.
        return submission_polygons[group];
    }

    void grand_scenery_cull_info::stuff_scenery(const view::instance& view, prepass_flags pass_flags) const
    {
        BENCHMARK();

        draw_flags initial = static_cast<draw_flags>(0u);
        draw_flags include = static_cast<draw_flags>(0u);
        draw_flags exclude = static_cast<draw_flags>(0u);

        if ((pass_flags & prepass_flags::add_draw_flag_0x1000) != 0)
        {
            initial = draw_flags::some_flag_0x1000;
        }

        if ((pass_flags & prepass_flags::include_reflect_in_ocean) != 0)
        {
            include = draw_flags::reflect_in_ocean;
        }

        if ((pass_flags & prepass_flags::include_rear_view) != 0)
        {
            initial |= draw_flags::rear_view_drawn;
        }

        // Native assigns the include mask: the last matching prepass flag wins.
        if ((pass_flags & prepass_flags::include_chopped_roads) != 0)
        {
            include = draw_flags::chopped_roadway;
        }
        else if ((pass_flags & prepass_flags::exclude_chopped_roads) != 0)
        {
            exclude = draw_flags::chopped_roadway;
        }

        if ((pass_flags & prepass_flags::include_any_shadow_casters) != 0)
        {
            include = draw_flags::cast_shadows;
        }

        if ((pass_flags & prepass_flags::exclude_high_quality) != 0)
        {
            exclude |= draw_flags::high_quality;
        }

        if ((pass_flags & prepass_flags::include_envmap_shadows) != 0)
        {
            include = draw_flags::envmap_shadow;
        }

        if (const scenery_cull_info* cull_info = this->find_cull_info(view))
        {
            const matrix4x4& cam_matrix = view.camera->current_key.view_matrix;

            const vector3& cam_position = view.camera->current_key.position.as_vector3();

            // 0x00B69C04 holds the aligned model currently being submitted; view consumers may read it.
            geometry::model*& current_model = *reinterpret_cast<geometry::model**>(0x00B69C04);

            for (const scenery_draw_info* draw_info = cull_info->first_draw_info; draw_info < cull_info->current_draw_info; ++draw_info)
            {
                draw_flags render = initial;

                instance_flags instance = draw_info->instance->flags;

                if (((renderer::low_quality_flags & prepass_flags::exclude_high_quality) == 0 || (instance & instance_flags::high_platform_only) == 0) &&
                    ((renderer::low_quality_flags & prepass_flags::exclude_high_quality) != 0 || (instance & instance_flags::low_platform_only) == 0 || (instance & instance_flags::envmap_shadow) != 0))
                {
                    uintptr_t address = reinterpret_cast<uintptr_t>(draw_info->model);

                    visible_state visible = static_cast<visible_state>(address & 0x03u);

                    geometry::model* model = reinterpret_cast<geometry::model*>(address - static_cast<std::uint32_t>(visible));

                    // 0x0079B0C3 stores the model before mapping flags; it is cleared only after submission.
                    current_model = model;

                    if ((instance & instance_flags::always_facing) != 0)
                    {
                        render |= draw_flags::always_facing;
                    }

                    if ((instance & instance_flags::chopped_roadway) != 0)
                    {
                        render |= draw_flags::chopped_roadway;
                    }

                    if ((instance & instance_flags::reflect_in_ocean) != 0)
                    {
                        render |= draw_flags::reflect_in_ocean;
                    }

                    if ((instance & instance_flags::envmap_shadow) != 0)
                    {
                        render |= draw_flags::sky_shade | draw_flags::envmap_shadow;
                    }

                    if ((instance & instance_flags::inverted_matrix) != 0)
                    {
                        render |= draw_flags::inverted_culling;
                    }

                    if ((instance & instance_flags::dont_receive_shadows) != 0)
                    {
                        render |= draw_flags::dont_receive_shadows;
                    }
                    
                    if ((instance & instance_flags::high_platform_only) != 0)
                    {
                        render |= draw_flags::high_quality;
                    }
                    
                    if ((pass_flags & prepass_flags::include_shadow_casters_static) != 0)
                    {
                        if ((instance & instance_flags::cast_shadow_volume) != 0 && (instance & instance_flags::cast_shadow_map_mesh) == 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }

                        if ((instance & instance_flags::cast_shadow_map) != 0 && (instance & instance_flags::cast_shadow_map_mesh) == 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }
                        
                        if ((instance & instance_flags::collidable) != 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }
                    }

                    if ((pass_flags & prepass_flags::include_only_smackable_casters) != 0)
                    {
                        if ((instance & instance_flags::collidable) != 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }
                    }
                    
                    // 0x0079B187 tests the final include mask, not the include_shadow_casters bit:
                    // any prepass flag that assigned include enables this block.
                    if (include != 0)
                    {
                        if ((instance & instance_flags::cast_shadow_volume) != 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }
                        
                        if ((instance & instance_flags::cast_shadow_map) != 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }

                        if ((instance & instance_flags::collidable) != 0)
                        {
                            render |= draw_flags::cast_shadows;
                        }
                    }

                    if (visible == visible_state::inside)
                    {
                        render |= draw_flags::fully_visible;
                    }

                    bool auto_passed = include == 0 && exclude == 0;
                    bool is_included = (include & render) != 0;
                    bool no_excluded = (exclude & render) == 0 && exclude != 0;

                    if (auto_passed || is_included || no_excluded)
                    {
                        const matrix4x4* local_world = draw_info->matrix;

                        const light::context::dynamic* context = nullptr;
                        bool skip_render = false;

                        if (local_world == nullptr)
                        {
                            local_world = &matrix4x4::identity();
                        }
                        else
                        {
                            if (model->is_lit())
                            {
                                constexpr float max_distance = 150.0f * 150.0f;

                                float distance = (local_world->row(3u).as_vector3() - cam_position).sqr_magnitude();

                                // Native takes the dynamic lighting path only when the squared distance is strictly below the threshold.
                                if (distance < max_distance)
                                {
                                    light::context::dynamic* lighting = frame_pool::instance.malloc<light::context::dynamic>();

                                    if (lighting != nullptr)
                                    {
                                        light_renderer::setup_light_context(*lighting, light::shaper_rigorous::scenery, local_world, &cam_matrix, &cam_position, &view);

                                        context = lighting;
                                        render &= ~draw_flags::always_facing;
                                    }
                                    else
                                    {
                                        // A failed lighting allocation skips submission but still updates the statistics.
                                        skip_render = true;
                                    }
                                }
                                else
                                {
                                    context = view.world_light_context;
                                }
                            }
                        }

                        if (!skip_render)
                        {
                            view.render(*current_model, local_world, context, render, nullptr, nullptr);
                        }

                        count_scenery_submission(view.id, *current_model);

                        // Cleared only on the submission path; filtered-out entries leave it set.
                        current_model = nullptr;
                    }
                }
            }
        }
    }

    auto grand_scenery_cull_info::find_cull_info(const view::instance& view) const -> const scenery_cull_info*
    {
        for (std::uint32_t i = 0u; i < this->cull_info_count; ++i)
        {
            const scenery_cull_info& cull_info = this->scenery_cull_infos[i];

            if (cull_info.view == &view)
            {
                return &cull_info;
            }
        }

        return nullptr;
    }

    auto grand_scenery_cull_info::get_cull_info_flags(const view::instance& view) const -> instance_flags
    {
        for (std::uint32_t i = 0u; i < this->cull_info_count; ++i)
        {
            const scenery_cull_info& cull_info = this->scenery_cull_infos[i];

            if (cull_info.view->id == view.id)
            {
                return cull_info.flags;
            }
        }

        return static_cast<instance_flags>(0u);
    }

    namespace
    {
        template <typename T>
        std::uint32_t scenery_checksum(const T& value)
        {
            // 0x0046CAD0(param, len, 0xFFFFFFFF) folds len after the payload: the second loop
            // xors (crc >> 24) ^ len and shifts len right arithmetically by 8 until it reaches 0.
            // With len 12 or 64 this is one extra byte, then return ~crc.
            static_assert(sizeof(T) == 12 || sizeof(T) == 64);
            const auto* table = reinterpret_cast<const std::uint32_t*>(0x009C6268);
            std::uint32_t checksum = 0xFFFFFFFFu;
            const auto append = [&](std::uint8_t byte)
            {
                checksum = (checksum << 8) ^ table[(checksum >> 24) ^ byte];
            };

            const auto* bytes = reinterpret_cast<const std::uint8_t*>(&value);
            for (size_t i = 0u; i < sizeof(value); ++i)
            {
                append(bytes[i]);
            }
            append(static_cast<std::uint8_t>(sizeof(value)));
            return ~checksum;
        }

        std::int32_t preculler_cell(const scenery_cull_info& info)
        {
            // 0x007A4C23..0x007A4CE7 clears the valid flag in stages; 0x007A4CE5
            // always writes -1 first and only overwrites it when the flag survives.
            const auto mode = *reinterpret_cast<const std::int32_t*>(0x00A72C28);
            bool valid = true;
            if (mode == 0)
            {
                valid = false;
            }
            else if (mode == 2)
            {
                if (global::real_time_frames % 61 < 15)
                {
                    valid = false;
                }
            }
            else if (mode == 3)
            {
                // Native evaluates sqrt in x87 extended precision from the float velocity.
                const auto& velocity = info.view->camera->velocity_key.position;
                const double x = velocity.x;
                const double y = velocity.y;
                const double z = velocity.z;
                if (std::sqrt(x * x + y * y + z * z) < *reinterpret_cast<const float*>(0x00B71438))
                {
                    valid = false;
                }
            }

            // 0x007A4C89..0x007A4C97 checks the preculler disable switch after modes 0/2/3.
            if (*reinterpret_cast<const std::int32_t*>(0x00B69BF0) > 0 && mode != 2)
            {
                valid = false;
            }

            // 0x007A4C99/0x007A4CAF truncate position.y then position.x via 0x87EAC0:
            // signed arithmetic shift by 5, mask 7 bits (low dword of the 64-bit truncation).
            const auto cell = [](float coordinate) -> std::uint32_t
            {
                return static_cast<std::uint32_t>(math::truncate_to_int32(coordinate)) >> 5;
            };
            const auto disabled_y = cell(info.position.y);
            const auto disabled_x = cell(info.position.x);
            const auto* disabled = reinterpret_cast<const std::uint8_t*>(0x00B690C8);
            const auto index = (disabled_y & 127u) * 128u + (disabled_x & 127u);
            if ((disabled[index >> 3] & (1u << (index & 7u))) != 0u)
            {
                valid = false;
            }

            // 0x007A4CD2..0x007A4CE3 checks the shadow map view id after the grid test.
            const auto id = info.view->id;
            if (id == view_id::player1_shadowmap || id == view_id::player2_shadowmap)
            {
                valid = false;
            }

            if (!valid)
            {
                return -1;
            }

            // 0x007A4CF0..0x007A4D13 truncates position.y and position.x again. Each
            // scenery record covers a repeating 32 by 32 subset of the grid.
            const auto y = cell(info.position.y);
            const auto x = cell(info.position.x);
            return static_cast<std::int32_t>((y & 31u) * 32u + (x & 31u));
        }

        // 0x0079FA60 tests only the cell sign. The index, table length and base pointer
        // are used directly, as in the native lookup through pack+0x34 and instance+0x1C.
        bool is_preculled(const scenery::pack& pack, const scenery::instance& instance, std::int32_t cell)
        {
            if (cell < 0)
            {
                return false;
            }

            const auto offset = static_cast<std::ptrdiff_t>(instance.preculler_info_index) * 0x80;
            const auto base = reinterpret_cast<std::uintptr_t>(pack.preculler_infos.begin()) + static_cast<std::uintptr_t>(offset);
            const auto* bits = reinterpret_cast<const std::uint8_t*>(base);
            return (bits[cell >> 3] & (1u << (cell & 7))) != 0u;
        }
    }

    void grand_scenery_cull_info::do_culling()
    {
        BENCHMARK();

        this->first_draw_info = reinterpret_cast<scenery_draw_info*>(0x00B5A4F0);
        this->current_draw_info = reinterpret_cast<scenery_draw_info*>(0x00B5A4F0);
        this->top_draw_info = reinterpret_cast<scenery_draw_info*>(0x00B68F50);

        // Native compares the count as signed (JLE/JL against [this+0x3c0]).
        for (std::int32_t i = 0; i < static_cast<std::int32_t>(this->cull_info_count); ++i)
        {
            scenery_cull_info& cull_info = this->scenery_cull_infos[i];

            cull_info.position = cull_info.view->camera->current_key.position.as_vector3();
            cull_info.direction = cull_info.view->camera->current_key.direction.as_vector3();
            cull_info.pixelation = cull_info.view->pixelation;
            cull_info.preculler_section_number = preculler_cell(cull_info);
        }

        for (std::int32_t i = 0; i < static_cast<std::int32_t>(this->cull_info_count); ++i)
        {
            scenery_cull_info& cull_info = this->scenery_cull_infos[i];

            cull_info.first_draw_info = this->current_draw_info;
            cull_info.current_draw_info = this->current_draw_info;
            cull_info.top_draw_info = this->top_draw_info;

            this->cull_view(cull_info);

            this->current_draw_info = cull_info.current_draw_info;
        }

        // Accumulate the completed queues before the frame allocator can reuse their matrices.
        std::uint32_t checksum = 0u;
        for (std::int32_t i = 0; i < static_cast<std::int32_t>(this->cull_info_count); ++i)
        {
            const auto& info = this->scenery_cull_infos[i];
            for (auto* entry = info.first_draw_info; entry < info.current_draw_info; ++entry)
            {
                const auto address = reinterpret_cast<uintptr_t>(entry->model) & ~uintptr_t(3);
                checksum += reinterpret_cast<const geometry::model*>(address)->key;
                if (entry->matrix != nullptr)
                {
                    checksum += scenery_checksum(*entry->matrix);
                }
            }
        }
        *reinterpret_cast<std::uint32_t*>(0x00B69BFC) += checksum;
    }

    namespace
    {
        // 0x007A4900 and 0x007A4B60 read user_infos[section] without a table-length check.
        // A section outside 0..2799 reads neighboring manager fields as a user_info pointer.
        scenery::pack* loaded_scenery(std::int32_t section)
        {
            const auto table = reinterpret_cast<std::uintptr_t>(&visible_section::manager::instance.user_infos[0]);
            const auto* user = *reinterpret_cast<visible_section::user_info* const*>(table + static_cast<std::uintptr_t>(section) * sizeof(void*));
            return user == nullptr ? nullptr : user->scenery;
        }

        // 0x0079A850 (size 0x52): scan for a stored section and replace it with a hole, or append.
        // Native compares the stored int16 sign-extended to the full int32 section (MOVSX/CMP EDI).
        // On append it writes at count % capacity (signed IDIV) and returns count + 1 even when full.
        auto toggle_section(std::uint16_t* sections, std::int32_t count, std::int32_t capacity, std::int32_t section) -> std::int32_t
        {
            // Native scans to raw count even when count > capacity; the scan_limit cap is defensive.
            // With capacity == 0 the scan still runs, but append below avoids the native division by zero.
            const std::int32_t scan_limit = capacity > 0 && count > capacity ? capacity : count;
            for (std::int32_t i = 0; i < scan_limit; ++i)
            {
                if (static_cast<std::int32_t>(static_cast<std::int16_t>(sections[i])) == section)
                {
                    sections[i] = std::numeric_limits<std::uint16_t>::max();
                    return count;
                }
            }

            if (capacity != 0)
            {
                sections[count % capacity] = static_cast<std::uint16_t>(section);
            }

            return count + 1;
        }
    }

    void grand_scenery_cull_info::cull_view(scenery_cull_info& cull_info)
    {
        BENCHMARK();

        std::uint16_t sections[0x80];
        const auto count = this->what_sections_should_we_draw(sections, std::size(sections), cull_info);

        for (std::uint32_t i = 0u; i < count; ++i)
        {
            // 0x007A4B60 sign-extends the stored int16 and skips negative entries (toggle holes).
            const auto section = static_cast<std::int16_t>(sections[i]);
            if (section < 0)
            {
                continue;
            }

            scenery::pack* pack = loaded_scenery(section);
            if (pack != nullptr && pack->tree_nodes.begin() != nullptr)
            {
                this->tree_cull(*pack, cull_info);
            }
        }
    }

    auto grand_scenery_cull_info::what_sections_should_we_draw(std::uint16_t* sections, std::uint32_t capacity, scenery_cull_info& cull_info) -> std::uint32_t
    {
        BENCHMARK();

        const view_id id = cull_info.view->id;
        const view::instance* camera_view = cull_info.view;
        if (id == view_id::player1_shadowmap || id == view_id::player2_shadowmap)
        {
            // Shadow-map views use the matching player camera (view::instance::views[player].camera).
            const view_id player = id == view_id::player1_shadowmap ? view_id::player1 : view_id::player2;
            camera_view = &view::instance::views[player];
        }

        const auto& position = camera_view->camera->current_key.position.as_vector3();
        const auto* drivable = visible_section::manager::instance.get_drivable_section(position);
        std::uint32_t count = 0u;

        if (drivable == nullptr)
        {
            // Outside the visibility map, keep the loaded pack order.
            const auto& packs = scenery::pack::list;
            // Native walks the whole list even after the output buffer is full: the signed
            // remainder test runs first and the capacity test only guards the store.
            for (const auto* node = packs.node_begin(); node != packs.node_end(); node = *node->next_ref())
            {
                const auto* pack = static_cast<const scenery::pack*>(node);
                // Native reads a DWORD at +0x0C (section_number plus 2 bytes of alignment/padding before
                // polygon_in_memory_count) and uses signed IDIV by 100; for normal 0..2699 this matches.
                std::int32_t raw_section = 0;
                std::memcpy(&raw_section, &pack->section_number, sizeof(raw_section));
                if (raw_section % 100 < 10 && count < capacity)
                {
                    sections[count++] = static_cast<std::uint16_t>(raw_section);
                }
            }
        }
        else
        {
            const auto append_loaded = [&](std::int32_t section)
            {
                // Native checks user_infos and user->scenery before the capacity test.
                if (loaded_scenery(section) != nullptr && count < capacity)
                {
                    sections[count++] = static_cast<std::uint16_t>(section);
                }
            };

            // Common scenery sections (2600..2699): append when a loaded user_info has scenery.
            for (std::uint16_t section = game_provider::shared_scenery_section; section < game_provider::maximum_sections(); ++section)
            {
                append_loaded(section);
            }

            // Native reads the visible-section count as int16 (MOVSX) and rereads it each iteration;
            // a full output buffer does not stop the scan.
            for (std::int32_t i = 0; i < static_cast<std::int16_t>(drivable->visible_section_count); ++i)
            {
                // Native reads the section as int16 (MOVSX) and skips negative values (TEST/JL).
                const auto section = static_cast<std::int16_t>(drivable->visible_sections[i]);
                if (section >= 0)
                {
                    append_loaded(section);
                }
            }
        }

        // Shadow maps borrow the player's camera but do not publish its zone.
        if (id == view_id::player1)
        {
            // Native publishes zone only for player1: drivable int16 section_number sign-extended, or -1.
            const std::uint32_t zone = drivable == nullptr
                ? std::numeric_limits<std::uint32_t>::max()
                : static_cast<std::uint32_t>(static_cast<std::int32_t>(static_cast<std::int16_t>(drivable->section_number)));
            if (zone != visible_section::manager::current_zone_number)
            {
                visible_section::manager::current_zone_number = zone;
            }

            // Native: toggle selected section only when selected != 0 and (real_time_frames / 5) is odd (signed /5).
            const std::int32_t selected = *reinterpret_cast<const std::int32_t*>(0x00B69BD4);
            if (selected != 0 && ((global::real_time_frames / 5) & 1) != 0)
            {
                count = static_cast<std::uint32_t>(toggle_section(sections, static_cast<std::int32_t>(count), static_cast<std::int32_t>(capacity), selected));

                // Native reloads the selected section after the first toggle (0x7A4AE1).
                const std::int32_t selected_after_toggle = *reinterpret_cast<const std::int32_t*>(0x00B69BD4);
                const std::int32_t quotient = selected_after_toggle / 100; // signed IDIV
                const std::int32_t remainder = selected_after_toggle % 100; // signed IDIV remainder
                const std::uint8_t al = static_cast<std::uint8_t>(static_cast<std::uint8_t>(quotient) + 0x40u);
                const std::int32_t lod = static_cast<std::int32_t>(visible_section::manager::section_lod_offset);

                // Native checks AL (quotient+0x40, low byte only) as a signed byte: >= 0x41 and <= 0x54.
                // It also requires remainder >= 1 and remainder < lod (signed int32 compare).
                if (static_cast<std::int8_t>(al) >= 0x41 && static_cast<std::int8_t>(al) <= 0x54 && remainder >= 1 && remainder < lod)
                {
                    const std::int32_t section2 = static_cast<std::int32_t>(static_cast<std::uint32_t>(lod) + static_cast<std::uint32_t>(selected_after_toggle));
                    count = static_cast<std::uint32_t>(toggle_section(sections, static_cast<std::int32_t>(count), static_cast<std::int32_t>(capacity), section2));
                    // Native returns the raw post-toggle count here (RET 0xC, can exceed capacity).
                    // The clamp is a project guard: cull_view would otherwise read sections[capacity..]
                    // past the 128-entry stack buffer, which cannot be reproduced portably.
                    return math::min(count, capacity);
                }
            }
        }

        // Native returns the raw count (can reach 130 after two toggles on a full 128-slot buffer).
        // Clamping is a project guard against out-of-bounds stack reads in cull_view.
        return math::min(count, capacity);
    }

    void grand_scenery_cull_info::tree_cull(scenery::pack& pack, scenery_cull_info& cull_info)
    {
        BENCHMARK();

        // Native has 64 pointer entries and 64 state bytes on the stack and no bounds check.
        // The larger buffer is a project guard against overwriting adjacent stack data.
        const std::uint32_t max_stack = 0x200;

        visible_state state[max_stack];
        const scenery::tree_node* stack[max_stack];

        stack[0] = pack.tree_nodes.begin();
        state[0] = visible_state::partial;

        std::uint32_t top = 1u;

        while (top > 0u)
        {
            top--;

            const scenery::tree_node* current = stack[top];

            visible_state visible = state[top];

            if (visible == visible_state::partial)
            {
                visible = cull_info.view->get_visible_state_sb(current->bbox_min, current->bbox_max, nullptr);
            }

            if (visible != visible_state::outside)
            {
                for (std::int32_t i = 0; i < current->child_count; ++i)
                {
                    const std::int16_t index = current->children[i];

                    if (index < 0)
                    {
                        // 0x0079FE40 rereads pack+0x2c on every push: the base is not cached.
                        stack[top] = pack.tree_nodes.begin() + static_cast<std::ptrdiff_t>(-static_cast<std::int32_t>(index));
                        state[top] = visible;

                        top++;
                    }
                    else
                    {
                        this->draw_a_scenery(pack, static_cast<size_t>(index), cull_info, visible);
                    }
                }
            }
        }
    }

    namespace
    {
        // A visible object below its model threshold can still contribute flares.
        model_lod select_scenery_lod(const scenery::info& info, instance_flags flags, instance_flags pass, std::int32_t pixels, float distance)
        {
            if ((pass & (instance_flags::environment_map | instance_flags::reflection)) != 0)
            {
                if (pixels < 32)
                {
                    return model_lod::count;
                }
                if ((flags & instance_flags::chopped_roadway) != 0)
                {
                    return model_lod::c;
                }
                return (flags & (instance_flags::reflect_in_ocean | instance_flags::envmap_shadow)) != 0 ? model_lod::a : model_lod::d;
            }

            if ((pass & instance_flags::include_rear_view) != 0)
            {
                return pixels >= 32 ? model_lod::c : model_lod::count;
            }
            if (static_cast<std::int32_t>(view::mode::current()) >= static_cast<std::int32_t>(view_mode::two_h))
            {
                return pixels >= 23 ? model_lod::c : model_lod::count;
            }
            if (pixels < 18)
            {
                return model_lod::count;
            }

            const auto* model = info.models[static_cast<std::uint32_t>(model_lod::a)];
            const auto* solid = model == nullptr ? nullptr : model->solid;
            if (solid != nullptr && static_cast<std::int16_t>(solid->poly_count) >= 40)
            {
                const float density = solid->density < 6.0f ? 6.0f : solid->density;
                const double pixels_per_unit = static_cast<double>(pixels) / density;
                // The x87 comparisons also choose C for an unordered ratio.
                if (!(distance < 25.0f) && !(pixels_per_unit >= 8.7f))
                {
                    return model_lod::c;
                }
            }

            const auto detail = options::world_detail;
            return detail == 2u || detail == 3u ? model_lod::a : model_lod::c;
        }
    }

    void grand_scenery_cull_info::draw_a_scenery(scenery::pack& pack, size_t instance_index, scenery_cull_info& cull_info, visible_state state)
    {
        BENCHMARK();

        auto& instance = pack.instances[instance_index];
        if (is_preculled(pack, instance, cull_info.preculler_section_number))
        {
            return;
        }

        auto flags = instance.flags;
        if ((flags & instance_flags::envmap_shadow) != 0 && static_cast<std::int32_t>(options::shadow_detail) >= 2)
        {
            return;
        }

        const auto reflection_flags = instance_flags::include_reflection | instance_flags::include_reflection_ng;
        if ((flags & reflection_flags) != 0)
        {
            flags |= reflection_flags;
        }

        const auto filter = static_cast<std::uint32_t>(flags) ^ 0xFFFFFFC0u;
        if ((static_cast<std::uint32_t>(cull_info.flags) & filter & 0x080000FFu) != 0u)
        {
            return;
        }

        // Native tests the incoming state against partial only. Outside is not re-tested here.
        if (state == visible_state::partial)
        {
            state = cull_info.view->get_visible_state_sb(instance.bbox_min, instance.bbox_max, nullptr);
            if (state == visible_state::outside)
            {
                return;
            }
        }

        auto& info = pack.infos[instance.scenery_info_number];
        float distance;
        auto pixels = get_pixel_size(cull_info, instance.position, info.radius + 6.0f, distance);
        if (pixels <= 1)
        {
            return;
        }
        if ((instance.flags & instance_flags::visible_further) != 0)
        {
            pixels = static_cast<std::int32_t>(static_cast<std::uint32_t>(pixels) + 10u);
        }

        const auto lod = select_scenery_lod(info, instance.flags, cull_info.flags, pixels, distance);
        if (lod == model_lod::count)
        {
            commit_scenery_flares(instance, info, cull_info);
            return;
        }
        this->commit_scenery(instance, info, cull_info, lod, state);
    }

    bool grand_scenery_cull_info::commit_scenery(scenery::instance& instance, scenery::info& info, scenery_cull_info& cull_info, model_lod lod, visible_state state)
    {
        BENCHMARK();

        grand_scenery_cull_info::commit_scenery_flares(instance, info, cull_info);

        geometry::model* rendered = info.models[static_cast<std::uint32_t>(lod)];

        // A model without a solid still contributes its key to the view queue.
        // view::instance::render checks the solid when consuming the entry.
        if (rendered == nullptr)
        {
            return false;
        }

        instance_flags include = instance.flags;
        instance_flags exclude = cull_info.flags;

        if ((include & instance_flags::identity_matrix) != 0)
        {
            if (cull_info.current_draw_info >= cull_info.top_draw_info)
            {
                return false;
            }

            scenery_draw_info* draw_info = cull_info.current_draw_info++;

            draw_info->model = reinterpret_cast<geometry::model*>(reinterpret_cast<char*>(rendered) + static_cast<uintptr_t>(state));
            draw_info->matrix = nullptr;
            draw_info->instance = &instance;
        }
        else
        {
            // 0x0079FC92 allocates and transforms the matrix before 0x0079FCE3 checks the queue limit.
            matrix4x4* matrix = frame_pool::instance.malloc<matrix4x4>();

            if (matrix == nullptr)
            {
                return false;
            }

            grand_scenery_cull_info::create_transform(instance, matrix);

            if ((exclude & include & instance_flags::envmap_shadow) != 0)
            {
                matrix->m43 += 2.0f;
            }

            if ((exclude & instance_flags::reflection) != 0)
            {
                math::flip_sign(matrix->m33);
            }

            if (cull_info.current_draw_info >= cull_info.top_draw_info)
            {
                return false;
            }

            scenery_draw_info* draw_info = cull_info.current_draw_info++;

            draw_info->model = reinterpret_cast<geometry::model*>(reinterpret_cast<char*>(rendered) + static_cast<uintptr_t>(state));

            if ((exclude & instance_flags::enable_wind) != 0 && (include & instance_flags::swayable) != 0)
            {
                const auto phase = math::truncate_to_int32(static_cast<double>(matrix->m41) * 60.0) % 360;
                grand_scenery_cull_info::create_wind_matrix(cull_info.view, phase, *matrix);
            }

            draw_info->matrix = matrix;
            draw_info->instance = &instance;
        }

        return true;
    }

    void grand_scenery_cull_info::commit_scenery_flares(scenery::instance& instance, scenery::info& info, scenery_cull_info& cull_info)
    {
        if (grand_scenery_cull_info::info_has_markers(info))
        {
            grand_scenery_cull_info::commit_flares(instance, info.models[static_cast<std::uint32_t>(model_lod::c)], cull_info);
        }
    }

    bool grand_scenery_cull_info::info_has_markers(scenery::info& info)
    {
        std::uint32_t& flags = info.flags;

        if ((flags & 1u) == 0)
        {
            geometry::model* model = info.models[static_cast<std::uint32_t>(model_lod::c)];

            if (model == nullptr)
            {
                flags |= 1u;
                return false;
            }

            if (model->solid == nullptr)
            {
                return false;
            }

            if (model->solid->position_markers != nullptr && model->solid->position_marker_count != 0u)
            {
                flags |= 2u;
            }

            flags |= 1u;
        }

        return (flags & 2u) != 0;
    }

    void grand_scenery_cull_info::create_transform(const scenery::instance& instance, matrix4x4* matrix)
    {
        matrix->m11 = instance.rotation.m11;
        matrix->m12 = instance.rotation.m12;
        matrix->m13 = instance.rotation.m13;
        matrix->m14 = 0.0f;
        matrix->m21 = instance.rotation.m21;
        matrix->m22 = instance.rotation.m22;
        matrix->m23 = instance.rotation.m23;
        matrix->m24 = 0.0f;
        matrix->m31 = instance.rotation.m31;
        matrix->m32 = instance.rotation.m32;
        matrix->m33 = instance.rotation.m33;
        matrix->m34 = 0.0f;
        matrix->m41 = instance.position.x;
        matrix->m42 = instance.position.y;
        matrix->m43 = instance.position.z;
        matrix->m44 = 1.0f;
    }

    auto grand_scenery_cull_info::get_pixel_size(const scenery_cull_info& cull_info, const vector3& position, float radius, float& distance) -> std::int32_t
    {
        BENCHMARK();

        const double x = static_cast<double>(position.x) - cull_info.position.x;
        const double y = static_cast<double>(position.y) - cull_info.position.y;
        const double z = static_cast<double>(position.z) - cull_info.position.z;
        const auto& forward = cull_info.direction;
        if (-radius > z * forward.z + y * forward.y + x * forward.x)
        {
            return 0;
        }

        // The distance output and the surface distance are rounded independently.
        const double length = std::sqrt(x * x + z * z + y * y);
        distance = static_cast<float>(length);
        const float surface_distance = static_cast<float>(length - radius);
        double pixels = cull_info.pixelation;
        if (surface_distance > radius)
        {
            pixels *= static_cast<double>(radius) / surface_distance;
        }
        return math::truncate_to_int32(pixels);
    }

    void grand_scenery_cull_info::create_wind_matrix(const view::instance* view, std::int32_t degrees, matrix4x4& matrix)
    {
        BENCHMARK();

        matrix4x4 stack(matrix);

        float sin = math::sin(math::to_uint16_degrees(degrees + world_renderer::wind_angle));

        vector3 direction(1.0f, 0.0f, 0.0f);

        if (view->rain != nullptr)
        {
            direction = view->rain->prevail_wind_speed.as_vector3().normalized();
        }

        math::flip_sign(stack.m12);
        math::flip_sign(stack.m21);

        math::transform_vector(stack, direction);

        std::uint16_t angle = math::to_uint16_degrees(sin * 1.5f);

        math::create_axis_rotation_matrix(direction, angle, stack);

        math::rotate_matrix_z(stack, angle, stack);

        math::multiply_matrix(stack, matrix, matrix);
    }

    void grand_scenery_cull_info::commit_flares(const scenery::instance& instance, const geometry::model* model, const scenery_cull_info& cull_info)
    {
        BENCHMARK();

        const view_id id = cull_info.view->id;

        // 0x0073A2F0 marks the view before the id filter and rejects friend views already committed.
        if (flare_renderer::is_friend_flare_view_already_committed(id) || !flare_renderer::can_render_flares_in_view(id))
        {
            return;
        }

        // 0x79A989 reads [model+0x30] once before the loop and skips only when it is
        // null; it neither checks model itself nor re-reads solid per marker.
        const geometry::solid* const solid = model->solid;
        if (solid == nullptr)
        {
            return;
        }

        const auto mask = flare_renderer::create_flare_view_mask(id);
        const double max_distance = (id == view_id::player1 || id == view_id::player2) ? 500.0 : 100.0;
        const double max_distance_sq = max_distance * max_distance;

        matrix4x4 transform;
        create_transform(instance, &transform);

        // 0x0055C0F0 walks the marker array. The native per-marker gate tests the
        // pointer at [solid+0xC] (used again at 0x79AA36 for the pivot): the project
        // has no mapped pointer field there and keeps solid->pivot_matrix as the pivot.
        for (const auto* marker = model->next_position_marker(nullptr); marker != nullptr; marker = model->next_position_marker(marker))
        {
            auto* pool_flare = flare_renderer::get_next_flare(mask);
            if (pool_flare == nullptr)
            {
                continue;
            }

            const auto& pivot = solid->pivot_matrix;
            vector4 point(marker->matrix.m41 - pivot.m41, marker->matrix.m42 - pivot.m42, marker->matrix.m43 - pivot.m43, 1.0f);
            math::transform_point(transform, point);
            const vector3 position(point.x, point.y, point.z);

            const double dx = static_cast<double>(position.x) - cull_info.position.x;
            const double dy = static_cast<double>(position.y) - cull_info.position.y;
            const double dz = static_cast<double>(position.z) - cull_info.position.z;

            // Native FCOMPP(max^2, dist^2) leaves AH&0x05 as 0 for max >= dist (ordered),
            // or 5 when unordered; both have even parity, so JP accepts <= and unordered.
            // Only an ordered dist^2 > max^2 (C0) reaches 0x0073A160.
            if (dx * dx + dy * dy + dz * dz > max_distance_sq)
            {
                flare_renderer::remove_current_flare();
                continue;
            }

            const auto* weather = cull_info.view->rain;
            if (weather != nullptr && weather->road_dampness > 0.0f && position != pool_flare->position)
            {
                pool_flare->reflect_pos_z = 999.0f;
            }

            pool_flare->position = position;
            *reinterpret_cast<std::uint32_t*>(0x00B69C00) += scenery_checksum(pool_flare->position);

            if (marker->fparam > 0.0f)
            {
                pool_flare->type = flare::type::sun_flare + static_cast<flare::type>(math::truncate_to_int32(marker->fparam));
            }
            else if (marker->iparam == 6)
            {
                pool_flare->type = flare::type::lamppost;
            }
            else
            {
                pool_flare->type = flare::type::catseye_orange + static_cast<flare::type>(marker->iparam);
            }

            // Directionality depends on the raw marker, before conversion to a type byte.
            if ((marker->iparam >= 3 && marker->iparam <= 5) || math::float_bits(marker->fparam) == 0x41000000u)
            {
                const double x = static_cast<double>(position.x) - transform.m41;
                const double y = static_cast<double>(position.y) - transform.m42;
                // 0x79AC20 stores the uni_directional flag before 0x79AC2C calls
                // the 0x0046F690 normalization and before the direction is written.
                pool_flare->flags = flare::flags::uni_directional;
                const double length = std::sqrt(x * x + y * y);
                if (length == 0.0)
                {
                    pool_flare->direction = vector3(1.0f, 0.0f, 0.0f);
                }
                else
                {
                    const double inverse = 1.0 / length;
                    pool_flare->direction = vector3(static_cast<float>(x * inverse), static_cast<float>(y * inverse), 0.0f);
                }
            }
            else
            {
                pool_flare->flags = flare::flags::n_directional;
            }
        }
    }
}
