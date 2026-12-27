#include <hyperlib/renderer/vehicle_render_conn.hpp>
#include <hyperlib/assets/lights.hpp>
#include <hyperlib/assets/geometry.hpp>
#include <hyperlib/memory/fast_mem.hpp>
#include <hyperlib/vault/attrib.hpp>
#include <hyperlib/math.hpp>
#include <cstddef>
#include <cmath>
#include <cstring>

namespace hyper
{
    namespace
    {
        constexpr std::uintptr_t world_object_list = 0x00B77DB4;
        constexpr std::uintptr_t world_object_count = 0x00B77DBC;
        constexpr std::uintptr_t secondary_object_list = 0x00AA269C;
        constexpr std::uintptr_t secondary_object_count = 0x00AA26A4;
        constexpr std::uintptr_t car_light_profile_count = 0x00A732A0;
        constexpr std::uintptr_t color_table = 0x00A7328C;
        constexpr std::uintptr_t radius_table = 0x00A73274;
        constexpr std::uintptr_t falloff_table = 0x00A7327C;
        constexpr std::uintptr_t far_start_table = 0x00B74C80;
        constexpr std::uintptr_t far_end_table = 0x00A73294;
        constexpr std::uintptr_t offset_table = 0x00A73284;
        constexpr std::uintptr_t headlight_direction_scale = 0x009C2478;
        constexpr std::uintptr_t taillight_direction_scale = 0x009EEC7C;
        constexpr std::uintptr_t original_update = 0x007BF810;
        constexpr std::uintptr_t point_pool = 0x00B74C34;
        constexpr std::uintptr_t point_descriptors = 0x009EEC98;
        // Native records begin with the two x86 intrusive-list links.
        constexpr std::uintptr_t car_light_instance_offset = 0x08u;
        constexpr std::uintptr_t car_light_records_offset = 0x1414u;

        template <typename T>
        auto read_game_value(std::uintptr_t address) -> T
        {
            T value;
            std::memcpy(&value, reinterpret_cast<const void*>(address), sizeof(value));
            return value;
        }

        template <typename T>
        void write_game_value(std::uintptr_t address, const T& value)
        {
            std::memcpy(reinterpret_cast<void*>(address), &value, sizeof(value));
        }

        auto point_midpoint(const vector4& a, const vector4& b) -> vector3
        {
            return vector3((a.x + b.x) * 0.5f, (a.y + b.y) * 0.5f, (a.z + b.z) * 0.5f);
        }

        using point_list = vehicle_render_conn::point_list;

        auto allocate_point() -> std::uintptr_t
        {
            using allocate = std::uintptr_t(__cdecl*)(std::uintptr_t);
            return call_function<allocate>(0x00477BE0)(read_game_value<std::uintptr_t>(point_pool));
        }

        void release_point(std::uintptr_t node)
        {
            using release = std::uintptr_t(__cdecl*)(std::uintptr_t, std::uintptr_t);
            call_function<release>(0x0046F420)(read_game_value<std::uintptr_t>(point_pool), node);
        }

        void link_point(point_list& list, std::uintptr_t node)
        {
            const auto tail = list.last;
            list.last = node;
            write_game_value(tail, node);
            write_game_value(node, reinterpret_cast<std::uintptr_t>(&list));
        }

        void rollback_points(point_list& list, std::uintptr_t old_tail)
        {
            const auto sentinel = reinterpret_cast<std::uintptr_t>(&list);
            auto node = read_game_value<std::uintptr_t>(old_tail);
            write_game_value(old_tail, sentinel);
            list.last = old_tail;
            while (node != sentinel)
            {
                const auto next = read_game_value<std::uintptr_t>(node);
                release_point(node);
                node = next;
            }
        }

        // 0x007BEB90, specialized for the caller that only needs allocation success.
        bool append_model_points(std::uintptr_t owner, point_list& list, std::uintptr_t keys, unsigned count)
        {
            if (!read_game_value<std::uintptr_t>(owner + 0x3F4))
            {
                return true;
            }
            for (unsigned offset = 0; offset < 450; offset += 5)
            {
                const auto slot = read_game_value<std::uint32_t>(owner + 0x30C8) + offset;
                const auto tagged = read_game_value<std::uintptr_t>(owner + 0xCC0 + slot * sizeof(void*));
                const auto* model = reinterpret_cast<const geometry::model*>(tagged & ~std::uintptr_t{3});
                if (!model)
                {
                    continue;
                }
                for (auto* marker = model->next_position_marker(nullptr); marker; marker = model->next_position_marker(marker))
                {
                    for (unsigned i = 0; i < count; ++i)
                    {
                        if (marker->key != read_game_value<std::uint32_t>(keys + i * sizeof(std::uint32_t)))
                        {
                            continue;
                        }
                        const auto node = allocate_point();
                        if (!node)
                        {
                            return false;
                        }
                        write_game_value(node + 0x10, marker);
                        const auto& matrix = marker->matrix;
                        write_game_value(node + 4, vector3(matrix.m41, matrix.m42, matrix.m43));
                        link_point(list, node);
                    }
                }
            }
            return true;
        }

        auto append_vehicle_point(point_list& list, const vector4* points, unsigned index) -> bool
        {
            // The first four pairs follow the native jump table, not a perimeter traversal.
            constexpr unsigned pairs[][2] = {{0, 1}, {2, 3}, {0, 3}, {1, 2}};
            vector3 position(0.0f, 0.0f, 0.0f);
            float span = 0.0f;
            if (index >= 1 && index <= 4)
            {
                const auto& pair = pairs[index - 1];
                position = point_midpoint(points[pair[0]], points[pair[1]]);
            }
            else if (index == 9)
            {
                position = point_midpoint(points[0], points[1]);
                span = points[0].y - points[1].y;
            }

            const auto node = allocate_point();
            if (!node)
            {
                // Native insertion assumes success. Do not publish a null tail on pool exhaustion.
                return false;
            }
            if (index >= 5 && index <= 8)
            {
                const auto& source = points[index - 5];
                position = vector3(source.x, source.y, source.z);
            }
            else if (index == 9)
            {
                position.z = static_cast<float>(position.z + static_cast<double>(span) * read_game_value<float>(0x009C7950));
            }
            write_game_value(node + 4, position);
            write_game_value(node + 0x10, 0u);
            link_point(list, node);
            return true;
        }

        template <typename Visitor>
        void visit_render_objects(std::uintptr_t list, std::uintptr_t count, Visitor visit, bool count_first = false)
        {
            // Both native loops retain the cursor but reload the end after each virtual call.
            // Only the first pass reads its initial count before the array base.
            auto size = count_first ? read_game_value<std::uint32_t>(count) : 0u;
            auto base = read_game_value<std::uintptr_t>(list);
            if (!count_first)
            {
                size = read_game_value<std::uint32_t>(count);
            }
            auto cursor = base;
            while (cursor != base + size * sizeof(void*))
            {
                visit(read_game_value<std::uintptr_t>(cursor));
                base = read_game_value<std::uintptr_t>(list);
                size = read_game_value<std::uint32_t>(count);
                cursor += sizeof(void*);
            }
        }

        void render_world_objects(const view::instance& view, std::uint32_t reflection)
        {
            using render = void(__thiscall*)(void*, const view::instance&, std::uint32_t);
            visit_render_objects(world_object_list, world_object_count, [&](std::uintptr_t object)
            {
                const auto table = read_game_value<std::uintptr_t>(object);
                read_game_value<render>(table + 0x0Cu)(reinterpret_cast<void*>(object), view, reflection);
            }, true);
        }

        bool hidden_by_camera(const view::instance& view, std::uintptr_t object)
        {
            const auto head = reinterpret_cast<std::uintptr_t>(&view.camera_mover_list);
            const auto link = read_game_value<std::uintptr_t>(head);
            if (link == head || link == 0 || link == sizeof(void*))
            {
                return false;
            }

            const auto mover = link - sizeof(void*);
            const auto table = read_game_value<std::uintptr_t>(mover);
            using predicate = bool(__thiscall*)(std::uintptr_t);
            using lookup = std::uintptr_t(__thiscall*)(std::uintptr_t);
            if (read_game_value<predicate>(table + 0x30)(mover))
            {
                return false;
            }
            const auto current_table = read_game_value<std::uintptr_t>(mover);
            const auto target = read_game_value<lookup>(current_table + 0x10)(mover);
            return target && read_game_value<std::uint32_t>(target) == read_game_value<std::uint32_t>(object + 0x2C);
        }

        // The native frame allocator reserves a full slot but only XYZ are written.
        auto reserve_flare_position() -> vector3*
        {
            constexpr std::uintptr_t cursor = 0x00A8FF34;
            constexpr std::uintptr_t end = 0x00A8FF38;
            constexpr std::uintptr_t overflow = 0x00A8FF44;
            constexpr std::uintptr_t missing_bytes = 0x00A8FF48;
            const auto slot = read_game_value<std::uintptr_t>(cursor);
            if (slot + 16u >= read_game_value<std::uintptr_t>(end))
            {
                write_game_value(overflow, 1u);
                write_game_value(missing_bytes, read_game_value<std::uint32_t>(missing_bytes) + 16u);
                return nullptr;
            }
            write_game_value(cursor, slot + 16u);
            return reinterpret_cast<vector3*>(slot);
        }

        using submit_flares = void(__thiscall*)(std::uintptr_t, const view::instance&, vector3*, matrix4x4*,
            std::uint32_t, std::uint32_t, std::uint32_t, std::uint32_t);
        constexpr std::uintptr_t flare_submission = 0x007CBC40;

        using copy_transform = void(__cdecl*)(matrix4x4*, const matrix4x4*);

        struct flare_history
        {
            std::uintptr_t owner;

            auto index() const -> std::int16_t { return read_game_value<std::int16_t>(owner + 0x330); }
            auto count() const -> std::int16_t { return read_game_value<std::int16_t>(owner + 0x332); }
            auto transform(int i) const -> matrix4x4* { return reinterpret_cast<matrix4x4*>(owner + 0x240 + i * 64); }
            auto position(int i) const -> std::uintptr_t { return owner + 0x300 + i * 16; }

            void append(const matrix4x4& matrix, const vector3& point) const
            {
                auto next = index();
                if (next < 0)
                {
                    next = 0;
                }
                next = static_cast<std::int16_t>(next + 1);
                write_game_value(owner + 0x330, next < count() ? next : std::int16_t{0});
                // The native copy passes the middle two floats of each row through x87.
                call_function<copy_transform>(0x0044B400)(transform(index()), &matrix);
                write_game_value(position(index()), point);
            }

            void draw(const view::instance& view, int length) const
            {
                constexpr std::uintptr_t subdivisions = 0x00A732A8;
                for (int remaining = length; remaining > 0; --remaining)
                {
                    const int start = index() + remaining + 1;
                    const int first = start % length;
                    const auto from = position(first);
                    const auto a = read_game_value<vector3>(from);
                    const auto b = read_game_value<vector3>(position((start + 1) % length));
                    const vector3 delta(b.x - a.x, b.y - a.y, b.z - a.z);
                    for (int step = 0; step < read_game_value<int>(subdivisions); )
                    {
                        const float t = static_cast<float>(static_cast<double>(++step) / read_game_value<int>(subdivisions));
                        if (auto* point = reserve_flare_position())
                        {
                            const auto base = read_game_value<vector3>(from);
                            // Only the Z product is rounded to float before adding the origin.
                            point->x = static_cast<float>(base.x + static_cast<double>(delta.x) * t);
                            point->y = static_cast<float>(base.y + static_cast<double>(delta.y) * t);
                            point->z = base.z + static_cast<float>(delta.z * t);
                            call_function<submit_flares>(flare_submission)(owner, view, point, transform(first), 8, 0, 2, 1);
                        }
                    }
                }
            }
        };

        void render_object_flares(std::uintptr_t object, const view::instance& view, bool reflection, std::uint32_t flags)
        {
            if (read_game_value<std::uint8_t>(object + 0x60) || read_game_value<std::uint32_t>(object + 0x24) != 3)
            {
                return;
            }
            const auto owner = read_game_value<std::uintptr_t>(object + 0x40);
            if (!owner)
            {
                return;
            }
            alignas(16) matrix4x4 matrix;
            using get_transform = void(__thiscall*)(std::uintptr_t, matrix4x4*);
            const auto table = read_game_value<std::uintptr_t>(object);
            read_game_value<get_transform>(table + 0x18)(object, &matrix);
            alignas(16) vector3 point(matrix.m41, matrix.m42, matrix.m43);
            if (hidden_by_camera(view, object))
            {
                return;
            }
            const auto settings = read_game_value<std::uintptr_t>(object + 0x3C);
            const bool enabled = !settings || read_game_value<std::uint32_t>(settings + 0x478) != 0;
            call_function<submit_flares>(flare_submission)(owner, view, &point, &matrix, 0, reflection, flags, enabled);
            const flare_history history{read_game_value<std::uintptr_t>(object + 0x40)};
            if (reflection)
            {
                return;
            }
            if (view.id == view_id::player1 || view.id == view_id::player2)
            {
                history.append(matrix, point);
            }
            const auto motion = read_game_value<vector3>(read_game_value<std::uintptr_t>(object + 0x34));
            const int length = flare_history{owner}.count();
            const double x = motion.x, y = motion.y, z = motion.z;
            if (std::sqrt(x * x + y * y + z * z) > read_game_value<float>(0x009C7950) &&
                read_game_value<std::uint32_t>(owner + 0x13D8))
            {
                history.draw(view, length);
            }
        }

        void reflect_frontend_car(std::uintptr_t car, matrix4x4& matrix, vector3& point)
        {
            const auto dimensions = read_game_value<std::uintptr_t>(car + 0x3F0);
            const auto placement = read_game_value<std::uintptr_t>(car + 0x324C);
            const auto offset = read_game_value<vector3>(0x00A7A5A0);
            const double x = static_cast<double>(point.x) + offset.x;
            const double y = static_cast<double>(point.y) + offset.y;
            point.z += offset.z;
            matrix.m31 = -matrix.m31;
            matrix.m32 = -matrix.m32;
            matrix.m33 = -matrix.m33;

            const double height = static_cast<double>(read_game_value<float>(dimensions + 0x480)) *
                read_game_value<float>(0x009C87F0);
            const double distance = read_game_value<float>(placement + 0x110) - (height + height);
            point.x = static_cast<float>(x + matrix.m31 * distance);
            point.y = static_cast<float>(y + static_cast<float>(matrix.m32 * distance));
            point.z += static_cast<float>(matrix.m33 * distance);
        }

        void render_frontend_car(std::uintptr_t node, std::uintptr_t car, const view::instance& view, bool reflection)
        {
            const auto parameter = read_game_value<std::uint32_t>(car + 0x30C8);
            const auto source = reinterpret_cast<matrix4x4*>(node + 0xC10);
            alignas(16) matrix4x4 matrix;
            call_function<copy_transform>(0x0044B400)(&matrix, source);
            alignas(16) auto point = read_game_value<vector3>(node + 0xC00);
            if (reflection)
            {
                reflect_frontend_car(car, matrix, point);
            }

            // Shift the stored transform, leaving the snapshot for this submission unchanged.
            const double shift = read_game_value<float>(0x009C7950);
            source->m41 = static_cast<float>(source->m41 - source->m31 * shift);
            source->m42 = static_cast<float>(source->m42 - source->m32 * shift);
            source->m43 = static_cast<float>(source->m43 - source->m33 * shift);

            using submit = void(__thiscall*)(std::uintptr_t, const view::instance&, vector3*, matrix4x4*,
                std::uintptr_t, std::uintptr_t, std::uintptr_t, std::uint32_t, std::uint32_t,
                std::uint32_t, float, std::uint32_t, std::uint32_t);
            call_function<submit>(0x007DE460)(car, view, &point, &matrix, node + 0xC50, node + 0xD50,
                node + 0xC50, reflection, 0, reflection, 1.0f, parameter, parameter);
        }
    }

    namespace
    {
        constexpr float two_pi = 6.2831855f;
        constexpr float half_pi = 1.5707964f;

        float clamp_intensity(float value)
        {
            return value > 0.0f ? (value > 1.0f ? 1.0f : value) : 0.0f;
        }

        void advance_phase_counter(std::uintptr_t counter)
        {
            // INC wraps at 32 bits before the signed remainder is taken.
            const auto next = read_game_value<std::uint32_t>(counter) + 1u;
            const auto period = read_game_value<std::int32_t>(0x00A73250);
            write_game_value(counter, static_cast<std::int32_t>(next) % period);
        }

        float flare_sine(float radians)
        {
            // 0x0046DCD0 truncates before wrapping the angle, including negative phases.
            const double scaled = static_cast<double>(radians) * 10430.378f;
            constexpr double limit = 9223372036854775808.0;
            const auto ticks = scaled >= -limit && scaled < limit ? static_cast<std::int64_t>(scaled) : 0;
            return math::sin(static_cast<std::uint16_t>(ticks));
        }

        struct flare_channels
        {
            float head_a, head_b;
            float reverse_a, reverse_b;
            float brake_a, brake_b, brake_c;
            float red, blue, white;
            bool alternate;

            // Four keys share a pulse. Only the non-bright variants feed their
            // unclamped result back into the channel for subsequent nodes.
            float pulse(float phase, float& channel, bool feedback, std::uintptr_t offset_address) const
            {
                const float period = read_game_value<float>(0x00B77940);
                const float offset = read_game_value<float>(offset_address);
                const float angle = (two_pi / period) * phase + half_pi;
                advance_phase_counter(0x00B77B70);
                const float wave = flare_sine(angle);
                const float gate_period = read_game_value<float>(0x00B7504C);
                const float gate = flare_sine((two_pi / gate_period) * phase + offset + half_pi);
                const float intensity = (gate > 0.2f ? wave * wave : 0.0f) * channel;
                if (feedback)
                {
                    channel = intensity;
                }
                return intensity;
            }

            float white_pulse(float phase, std::int32_t index) const
            {
                const float period = read_game_value<float>(0x00B77940);
                const float angle = (two_pi / period) * phase + half_pi;
                advance_phase_counter(0x00B77B70);
                const float wave = flare_sine(angle);

                // 0x007CC45E..0x007CC48E samples and advances the second
                // counter between the two sine calls, only for this key.
                const float spacing = read_game_value<float>(0x00A7324C);
                const float frequency = read_game_value<float>(0x00A73248);
                const float node_angle = (static_cast<float>(index) * spacing + phase) * frequency + half_pi;
                advance_phase_counter(0x00B77B6C);
                const float modulation = flare_sine(node_angle);
                return flare_sine(wave * wave * modulation * white * read_game_value<float>(0x00A73254));
            }

            float intensity(std::uint32_t key, float phase, float blend, std::int32_t index)
            {
                switch (key)
                {
                case 0x41489594u: return pulse(phase, red, false, 0x00B74C58);
                case 0x1E4150B4u: return pulse(phase, red, true, 0x00B74C58);
                case 0x6A52A241u: return pulse(phase, blue, false, 0x00B75074);
                case 0xE662C161u: return pulse(phase, blue, true, 0x00B75074);
                case 0xB4348DBAu: return white_pulse(phase, index);
                case 0x28CD78F5u: return 1.0f;
                case 0x7ADF7EF8u: return reverse_b;
                case 0x7A5B2F25u: return reverse_a;
                case 0x31A66786u: return brake_a;
                case 0xBF700A79u: return brake_b;
                case 0xA2A2FC7Cu: return brake_c;
                case 0x9DB90133u: return alternate ? blend * head_a : head_a;
                case 0xD09091C6u: return alternate ? (1.0f - blend) * head_b : head_b;
                default: return 0.0f;
                }
            }
        };
    }

    // 0x0074D330 (image base 0x00400000), 10-argument __cdecl flare submission.
    // Evidence: 0x7CC641 CALL + ADD ESP,0x28 in 0x007CBC40; detour in patches/renderer/flare_renderer.cpp:20-56.
    // mode_flag is param_5 and node_mask is param_6 from the 0x007CBC40 caller; owner is in_ECX.
    // Not wired into existing call paths.
    void vehicle_render_conn::flare_submit_node(std::uintptr_t context, std::uintptr_t node, std::uintptr_t slot,
        float intensity, std::uint32_t mode_flag, std::uint32_t node_mask, std::uintptr_t owner)
    {
        using submit = void(__cdecl*)(std::uintptr_t, std::uintptr_t, std::uintptr_t, float,
            std::uint32_t, std::uint32_t, float, std::uint32_t, std::uint32_t, float);

        std::uint32_t reflection_override = 0u;
        std::uint32_t refl_type = 0u;
        std::uint32_t render_type = 0u;
        if (mode_flag == 0u)
        {
            // 0x7CC605..0x7CC623: reflection_override=0, refl_type=0, render_type=(node_mask&1)?1:0.
            render_type = (node_mask & 1u) != 0u ? 1u : 0u;
        }
        else
        {
            // 0x7CC625..0x7CC63D: reflection_override=[owner+0x13D4], refl_type=1, render_type=2.
            reflection_override = read_game_value<std::uint32_t>(owner + 0x13D4u);
            refl_type = 1u;
            render_type = 2u;
        }

        call_function<submit>(0x0074D330)(context, node, slot, intensity, refl_type, render_type, 1.0f, reflection_override, 0u, 1.0f);
    }

    namespace
    {
        void free_vehicle_storage(std::uintptr_t address)
        {
            call_function<void(__cdecl*)(std::uintptr_t)>(0x006A1590)(address);
        }

        void release_material_storage(light_material::instance* material)
        {
            if (material->info)
            {
                read_game_value<slot_pool*>(0x00AB0974)->free(material->info);
            }
        }

        void release_car_materials(std::uintptr_t owner)
        {
            const auto settings = read_game_value<std::uintptr_t>(owner + 0x3F0);
            if (settings)
            {
                auto& primary = *reinterpret_cast<light_material::instance**>(owner + 0x400);
                if (read_game_value<std::uint8_t>(settings + 0x470) && primary && primary->info)
                {
                    release_material_storage(primary);
                    primary->info = nullptr;
                }

                const auto current = read_game_value<std::uintptr_t>(owner + 0x3F0);
                if (read_game_value<std::uint8_t>(current + 0x471))
                {
                    const auto* secondary = read_game_value<light_material::instance*>(owner + 0x40C);
                    // 0x007D52EB checks the secondary but releases the primary again.
                    if (secondary && secondary->info)
                    {
                        release_material_storage(primary);
                        primary->info = nullptr;
                    }
                }
            }
            write_game_value(owner + 0x3F0, std::uintptr_t{0});
        }

        using tagged_model_slot = std::uint32_t;
        constexpr unsigned car_part_count = 90;
        constexpr unsigned lod_count = 5;

        void release_car_models(std::uintptr_t owner)
        {
            for (unsigned part = 0; part < car_part_count; ++part)
            {
                auto lod = read_game_value<std::int32_t>(owner + 0x30C8);
                auto slot = owner + 0xCC0 + (part * lod_count + lod) * sizeof(tagged_model_slot);
                for (; lod <= read_game_value<std::int32_t>(owner + 0x30CC); ++lod, slot += sizeof(tagged_model_slot))
                {
                    const auto tagged = read_game_value<tagged_model_slot>(slot);
                    auto* model = reinterpret_cast<geometry::model*>(tagged & ~std::uintptr_t{3});
                    if (model && model->key)
                    {
                        model->release_bindings();
                        read_game_value<slot_pool*>(0x00B74C04)->free(model);
                    }
                    write_game_value(slot, tagged_model_slot{0});
                }
            }
        }

        void release_car_lights(std::uintptr_t owner)
        {
            auto* pack = reinterpret_cast<light::dynamic_pack*>(owner + 0x13E0);
            light::dynamic_pack::unlink(pack);
            auto* records = reinterpret_cast<light::dynamic*>(owner + car_light_records_offset);
            for (std::uint32_t i = 0; i < read_game_value<std::uint32_t>(car_light_profile_count); ++i)
            {
                pack->lights.remove(&records[i]);
            }
        }

        // 0x0087EBD0 decrements before each call. During unwinding the
        // remaining prefix is destroyed without retrying the failed element.
        template <typename T, typename Release>
        void release_reverse(T* entries, unsigned count, Release release)
        {
            struct remaining_prefix
            {
                T* first;
                unsigned remaining;
                Release& release_entry;

                void drain()
                {
                    while (remaining != 0)
                    {
                        release_entry(first[--remaining]);
                    }
                }

                ~remaining_prefix() noexcept
                {
                    drain();
                }
            };

            remaining_prefix prefix{entries, count, release};
            prefix.drain();
        }

        void release_car_markers(std::uintptr_t owner)
        {
            const auto sentinel = owner + 0x458;
            for (auto node = read_game_value<std::uintptr_t>(sentinel); node != sentinel;
                 node = read_game_value<std::uintptr_t>(sentinel))
            {
                const auto next = read_game_value<std::uintptr_t>(node);
                const auto previous = read_game_value<std::uintptr_t>(node + 4);
                write_game_value(previous, next);
                write_game_value(next + 4, previous);
                fast_mem::instance.free(reinterpret_cast<void*>(node), 0x30u, nullptr);
            }
        }

        void release_car_points(std::uintptr_t owner)
        {
            auto* points = reinterpret_cast<point_list*>(owner + 0x4A8);
            release_reverse(points, 28, [](point_list& list) { list.clear(); });
        }

        void clear_car_slots(std::uintptr_t owner)
        {
            auto* slots = reinterpret_cast<tagged_model_slot*>(owner + 0xCC0);
            release_reverse(slots, car_part_count * lod_count, [](tagged_model_slot& slot) { slot = 0; });
        }

        void release_remaining_lights(std::uintptr_t owner)
        {
            auto& lights = reinterpret_cast<light::dynamic_pack*>(owner + 0x13E0)->lights;
            while (!lights.empty())
            {
                free_vehicle_storage(reinterpret_cast<std::uintptr_t>(lights.remove_first()));
            }
        }

        void release_embedded_models(std::uintptr_t owner)
        {
            auto* models = reinterpret_cast<geometry::model*>(owner + 0x14FC);
            release_reverse(models, 252, [](geometry::model& model) { model.release_bindings(); });
        }

        void release_car_attributes(std::uintptr_t owner)
        {
            using instance = attrib::instance;
            reinterpret_cast<instance*>(owner + 0x3248)->~instance();
        }

        struct car_member_cleanup
        {
            std::uintptr_t owner;
            void (*release)(std::uintptr_t);

            ~car_member_cleanup() noexcept(false)
            {
                release(owner);
            }
        };

        // The optional object at +0x44C is constructed by 0x007E5360.
        // Its two arrays have different pool owners and destruction contracts.
        struct attachment_base_cleanup
        {
            std::uintptr_t object;

            ~attachment_base_cleanup()
            {
                write_game_value(object, std::uintptr_t{0x009F1184});
            }
        };

        void release_attachment_records(std::uintptr_t object)
        {
            write_game_value(object, std::uintptr_t{0x009F2654});
            attachment_base_cleanup base{object};

            for (unsigned i = 0; i < 23; ++i)
            {
                const auto slot = object + 0x34 + i * 4u;
                if (const auto record = read_game_value<std::uintptr_t>(slot))
                {
                    write_game_value(record + 0x0C, std::uintptr_t{0});
                    read_game_value<slot_pool*>(0x00B74DA0)->free(reinterpret_cast<void*>(record));
                    write_game_value(slot, std::uintptr_t{0});
                }
            }

            for (unsigned i = 0; i < read_game_value<std::uint32_t>(object + 8); ++i)
            {
                const auto slot = object + 0x0C + i * 4u;
                if (const auto record = read_game_value<std::uintptr_t>(slot))
                {
                    // The range is cleared before releasing its entire capacity, not just the live elements.
                    const auto begin = read_game_value<std::uintptr_t>(record + 8);
                    write_game_value(record + 0x0C, begin);
                    if (begin)
                    {
                        const auto limit = read_game_value<std::uintptr_t>(record + 0x10);
                        fast_mem::instance.free(reinterpret_cast<void*>(begin), limit - begin, nullptr);
                    }
                    read_game_value<slot_pool*>(0x00B74DA4)->free(reinterpret_cast<void*>(record));
                    write_game_value(slot, std::uintptr_t{0});
                }
            }
        }

        // 0x007E6F00 returns the original address even when storage is released.
        auto destroy_car_attachment(std::uintptr_t object, std::uint32_t flags) -> std::uintptr_t
        {
            const auto vtable = read_game_value<std::uintptr_t>(object);
            const auto first_method = read_game_value<std::uintptr_t>(vtable);
            if (first_method != 0x007E6F00)
            {
                using destroy = std::uintptr_t(__thiscall*)(std::uintptr_t, std::uint32_t);
                return call_function<destroy>(first_method)(object, flags);
            }

            release_attachment_records(object);
            if (flags & 1u)
            {
                free_vehicle_storage(object);
            }
            return object;
        }

        void destroy_car_contents(std::uintptr_t owner)
        {
            // 0x00A4294C lists members in construction order. Separate guards
            // preserve cleanup of earlier members if a later release throws.
            car_member_cleanup members[] = {
                {owner, release_car_markers},
                {owner, release_car_points},
                {owner, clear_car_slots},
                {owner, release_remaining_lights},
                // The two inline lights have empty destructors (0x0074B8A0).
                {owner, release_embedded_models},
                {owner, release_car_attributes},
            };
            release_car_materials(owner);
            release_car_models(owner);
            write_game_value(owner + 0x2CA6, std::uint8_t{0});
            write_game_value(owner + 0x2CA8, std::uint32_t{0});
            if (auto object = read_game_value<std::uintptr_t>(owner + 0x44C))
            {
                destroy_car_attachment(object, 1u);
                write_game_value(owner + 0x44C, std::uintptr_t{0});
            }
            release_car_lights(owner);
        }

        void destroy_vehicle_settings(std::uintptr_t settings)
        {
            call_function<void(__thiscall*)(std::uintptr_t)>(0x007CE110)(settings);
        }

        // The unwind handler at 0x009AD670 also destroys the embedded settings.
        struct frontend_settings_guard
        {
            std::uintptr_t settings;

            ~frontend_settings_guard() noexcept(false)
            {
                destroy_vehicle_settings(settings);
            }
        };
    }

    auto vehicle_render_conn::point_owner::destroy(std::uint32_t flags) -> std::uintptr_t
    {
        const auto address = reinterpret_cast<std::uintptr_t>(this);
        destroy_car_contents(address);
        if (flags & 1u)
        {
            free_vehicle_storage(address);
        }
        return address;
    }

    void vehicle_render_conn::frontend_entry::replace_car(std::uintptr_t settings_source)
    {
        const auto entry = reinterpret_cast<std::uintptr_t>(this);
        const auto slot = entry + 0xBF8;
        if (auto* previous = read_game_value<point_owner*>(slot))
        {
            previous->destroy(1);
            write_game_value(slot, std::uintptr_t{0});
        }
        if (!settings_source)
        {
            return;
        }

        const auto settings = entry + 8;
        using update_settings = void(__thiscall*)(std::uintptr_t, std::uintptr_t);
        call_function<update_settings>(0x007B0430)(settings, settings_source);
        auto* storage = call_function<void*(__cdecl*)(std::uint32_t)>(0x006A1560)(0x3260);
        point_owner* car = nullptr;
        if (storage)
        {
            try
            {
                using construct = point_owner*(__thiscall*)(void*, std::uintptr_t);
                car = call_function<construct>(0x007E55E0)(storage, settings);
            }
            catch (...)
            {
                // The constructor unwind action at 0x009ADE40 releases raw storage only.
                using discard = void(__cdecl*)(void*, const void*, int);
                call_function<discard>(0x006A15D0)(storage, reinterpret_cast<const void*>(0x009F26C0), 0);
                throw;
            }
        }
        write_game_value(slot, car);
    }

    auto vehicle_render_conn::frontend_entry::initialize(std::uintptr_t settings_source, std::uint32_t context) -> frontend_entry*
    {
        const auto entry = reinterpret_cast<std::uintptr_t>(this);
        call_function<void(__thiscall*)(std::uintptr_t)>(0x00412350)(entry + 8);
        write_game_value(entry + 0xBF8, std::uintptr_t{0});
        try
        {
            this->replace_car(settings_source);
        }
        catch (...)
        {
            destroy_vehicle_settings(entry + 8);
            throw;
        }

        write_game_value(entry + 0xBFC, context);
        // Only the three position components are initialized. Padding at +0xC0C survives.
        write_game_value(entry + 0xC00, vector3(0.0f, 0.0f, 0.0f));
        const matrix4x4 identity(
            1.0f, 0.0f, 0.0f, 0.0f,
            0.0f, 1.0f, 0.0f, 0.0f,
            0.0f, 0.0f, 1.0f, 0.0f,
            0.0f, 0.0f, 0.0f, 1.0f);
        for (std::size_t i = 0; i < 9; ++i)
        {
            write_game_value(entry + 0xC10 + i * sizeof(matrix4x4), identity);
        }
        write_game_value(entry + 0xE50, std::uintptr_t{0});
        write_game_value(entry + 0xE5C, 0u);
        write_game_value(entry + 0xE60, 0u);
        write_game_value(entry + 0xE64, 0u);
        write_game_value(entry + 0xE54, 1u);
        write_game_value(entry + 0xE58, 1u);

        constexpr std::uintptr_t sentinel = 0x00B77970;
        const auto tail = read_game_value<std::uintptr_t>(sentinel + 4);
        write_game_value(tail, entry);
        write_game_value(sentinel + 4, entry);
        write_game_value(entry + 4, tail);
        write_game_value(entry, sentinel);
        return this;
    }

    void vehicle_render_conn::frontend_entry::destroy()
    {
        const auto entry = reinterpret_cast<std::uintptr_t>(this);
        frontend_settings_guard cleanup{entry + 8};
        call_function<void(__thiscall*)(frontend_entry*)>(0x00732840)(this);
        if (auto* car = read_game_value<point_owner*>(entry + 0xBF8))
        {
            car->destroy(1);
            write_game_value(entry + 0xBF8, std::uintptr_t{0});
        }
        if (auto* model = read_game_value<geometry::model*>(entry + 0xE50))
        {
            model->release_bindings();
            using release_slot = void(__cdecl*)(void*, geometry::model*);
            call_function<release_slot>(0x0046F420)(geometry::model::pool, model);
            write_game_value(entry + 0xE50, std::uintptr_t{0});
        }

        const auto previous = read_game_value<std::uintptr_t>(entry + 4);
        const auto next = read_game_value<std::uintptr_t>(entry);
        write_game_value(previous, next);
        write_game_value(next + 4, previous);
    }

    auto vehicle_render_conn::world_object::headlight_category() const -> std::uint32_t
    {
        const auto settings = read_game_value<std::uintptr_t>(reinterpret_cast<std::uintptr_t>(this) + 0x3C);
        return settings ? read_game_value<std::uint32_t>(settings + 0x478) : 8u;
    }

    auto vehicle_render_conn::world_object::both_headlights_enabled() const -> bool
    {
        const auto owner = read_game_value<std::uintptr_t>(reinterpret_cast<std::uintptr_t>(this) + 0x40);
        return owner && (read_game_value<std::uint32_t>(owner + 0x30C0) & 3u) == 3u;
    }

    auto vehicle_render_conn::world_object::headlight_color() const -> std::uint32_t
    {
        const auto owner = read_game_value<std::uintptr_t>(reinterpret_cast<std::uintptr_t>(this) + 0x40);
        return read_game_value<std::uint32_t>(owner + 0x14E4);
    }

    void vehicle_render_conn::world_object::release_render_resources()
    {
        const auto object = reinterpret_cast<std::uintptr_t>(this);
        if (!read_game_value<std::uint32_t>(object + 0x24))
        {
            return;
        }
        if (auto* car = read_game_value<point_owner*>(object + 0x40))
        {
            car->destroy(1);
            write_game_value(object + 0x40, std::uintptr_t{0});
        }
        if (const auto settings = read_game_value<std::uintptr_t>(object + 0x3C))
        {
            using release_reference = void(__thiscall*)(std::uintptr_t, std::uint32_t);
            call_function<release_reference>(0x007E1B00)(0x00B77018, read_game_value<std::uint32_t>(settings + 0x474));
            if (const auto remaining = read_game_value<std::uintptr_t>(object + 0x3C))
            {
                destroy_vehicle_settings(remaining);
                free_vehicle_storage(remaining);
            }
            const auto slot = read_game_value<std::uint32_t>(object + 0x68);
            write_game_value(object + 0x3C, std::uintptr_t{0});
            if (slot)
            {
                auto& available = *reinterpret_cast<std::uint32_t*>(0x00A732A4);
                available |= 1u << ((slot - 1u) & 31u);
                write_game_value(object + 0x68, 0u);
            }
        }
        call_function<void(__thiscall*)(std::uintptr_t)>(0x0080A450)(object + 0x2C);
        write_game_value(object + 0x24, 0u);
    }

    void vehicle_render_conn::point_list::clear()
    {
        const auto sentinel = reinterpret_cast<std::uintptr_t>(this);
        while (first != sentinel)
        {
            const auto node = first;
            first = read_game_value<std::uintptr_t>(node);
            if (last == node)
            {
                last = sentinel;
            }
            release_point(node);
        }
    }

    void vehicle_render_conn::point_owner::initialize_points(const vector4* points)
    {
        const auto owner = reinterpret_cast<std::uintptr_t>(this);
        if (!read_game_value<std::uintptr_t>(owner + 0x3F4) || read_game_value<std::uint16_t>(owner + 0x456))
        {
            return;
        }

        constexpr unsigned list_count = 28;
        auto* lists = reinterpret_cast<point_list*>(owner + 0x4A8);
        std::uintptr_t old_tails[list_count];
        for (unsigned index = 0; index < list_count; ++index)
        {
            old_tails[index] = lists[index].last;
            if (index == 10)
            {
                const auto settings = read_game_value<std::uintptr_t>(owner + 0x3F0);
                const auto part = read_game_value<std::uintptr_t>(settings + 0x17C);
                if (part && !call_function<bool(__thiscall*)(std::uintptr_t)>(0x007CA040)(part))
                {
                    continue;
                }
            }
            const auto descriptor = point_descriptors + index * 0x14;
            const auto count = read_game_value<std::uint8_t>(descriptor + 0x10);
            const bool success = count == 0xFF
                ? (!points || index >= 10 || append_vehicle_point(lists[index], points, index))
                : (!count || append_model_points(owner, lists[index], descriptor, count));
            if (!success)
            {
                // Keep pre-existing nodes intact so a retry cannot duplicate this pass.
                for (unsigned i = 0; i <= index; ++i)
                {
                    if (lists[i].last != old_tails[i])
                    {
                        rollback_points(lists[i], old_tails[i]);
                    }
                }
                return;
            }
        }
        write_game_value(owner + 0x456, std::uint16_t{1});
    }

    // 0x007CB9F0 (image base 0x00400000), __thiscall, no arguments.
    // Evidence: ev_75c8b16f8b03caa26add5bbbb535988f713da0dc5d9e0648a7a67e0bdb00b917
    // (rea-temp/native_007cb9f0.txt, original bundle carlights-cleanup-evidence-2026-12-12T07-04-20.675Z.json).
    // Walks tagged model slots and appends position-marker nodes to the owner's +0x458/+0x45C list.
    // Not called by existing code paths.
    void vehicle_render_conn::point_owner::collect_position_marker_nodes()
    {
        const auto owner = reinterpret_cast<std::uintptr_t>(this);
        if (read_game_value<std::uint32_t>(owner + 0x3F4u) == 0u) // 0x7CB9F6..0x7CBA02
        {
            return;
        }

        std::int32_t last_key_7adf = -1; // 0x7CBA12, ESP+0x18 in native frame
        std::int32_t last_key_7a5b = -1; // 0x7CBA0E, ESP+0x14 in native frame
        std::int32_t slot_counter = 0x59; // 0x7CBA16
        std::int32_t slot_index = 0x1BD; // 0x7CBA1B
        do
        {
            const auto slot = read_game_value<std::int32_t>(owner + 0x30C8u) + slot_index; // 0x7CBA23..0x7CBA29
            const auto tagged = read_game_value<std::uintptr_t>(owner + 0xCC0u + static_cast<std::uintptr_t>(slot) * sizeof(void*)); // 0x7CBA2D
            const auto* const model = reinterpret_cast<const geometry::model*>(tagged & ~std::uintptr_t{3u}); // 0x7CBA34
            if (model != nullptr) // 0x7CBA3B
            {
                for (auto* marker = model->next_position_marker(nullptr); marker != nullptr; marker = model->next_position_marker(marker)) // 0x7CBA41..0x7CBA4A, 0x7CBC0B..0x7CBC17
                {
                    const std::uint32_t key = marker->key; // 0x7CBA60
                    std::uint8_t node_type = 0u;
                    bool create_node = false;

                    switch (key)
                    {
                    case 0x7ADF7EF8u: // 0x7CBA62..0x7CBA6E, 0x7CBB4D..0x7CBB66
                        // Accept when key was not seen for a different positive slot_counter (signed <= 0 or same counter).
                        if (last_key_7adf == slot_counter || last_key_7adf < 1)
                        {
                            node_type = 3u;
                            last_key_7adf = slot_counter;
                            create_node = true;
                        }
                        break;
                    case 0x41489594u: // 0x7CBA74..0x7CBA7C, 0x7CBAAF
                        node_type = 0x0Au;
                        create_node = true;
                        break;
                    case 0x1E4150B4u: // 0x7CBA7E..0x7CBA84, 0x7CBAA8
                        node_type = 5u;
                        create_node = true;
                        break;
                    case 0x28CD78F5u: // 0x7CBA86..0x7CBA8C, 0x7CBAA1
                        node_type = 0x0Cu;
                        create_node = true;
                        break;
                    case 0x31A66786u: // 0x7CBA8E..0x7CBA94, 0x7CBA9A
                        node_type = 1u;
                        create_node = true;
                        break;
                    case 0x6A52A241u: // 0x7CBAB6..0x7CBABC, 0x7CBB46
                        node_type = 0x0Bu;
                        create_node = true;
                        break;
                    case 0x7A5B2F25u: // 0x7CBAC2..0x7CBAC8, 0x7CBB2B..0x7CBB44
                        // Same guard shape as 0x7ADF7EF8, tracked independently.
                        if (last_key_7a5b == slot_counter || last_key_7a5b < 1)
                        {
                            node_type = 3u;
                            last_key_7a5b = slot_counter;
                            create_node = true;
                        }
                        break;
                    case 0x7A5BCF69u: // 0x7CBACA..0x7CBAD0, 0x7CBAD6
                        node_type = 0u;
                        create_node = true;
                        break;
                    case 0xBF700A79u: // 0x7CBB6B..0x7CBB73, 0x7CBA9A
                        node_type = 1u;
                        create_node = true;
                        break;
                    case 0x9DB90133u: // 0x7CBB79..0x7CBB7F, 0x7CBAD6
                        node_type = 0u;
                        create_node = true;
                        break;
                    case 0xA2A2FC7Cu: // 0x7CBB85..0x7CBB8B, 0x7CBA9A
                        node_type = 1u;
                        create_node = true;
                        break;
                    case 0xB4348DBAu: // 0x7CBB91..0x7CBB97, 0x7CBB99
                        node_type = 7u;
                        create_node = true;
                        break;
                    case 0xD09091C6u: // 0x7CBBA3..0x7CBBA9, 0x7CBAD6
                        node_type = 0u;
                        create_node = true;
                        break;
                    case 0xE662C161u: // 0x7CBBAF..0x7CBBB5, 0x7CBBB7
                        node_type = 6u;
                        create_node = true;
                        break;
                    default: // 0x7CBC0B
                        break;
                    }

                    if (!create_node)
                    {
                        continue;
                    }

                    auto* const node = static_cast<std::uint8_t*>(fast_mem::instance.malloc(0x30u, nullptr)); // 0x7CBAD8..0x7CBAE1
                    if (node == nullptr)
                    {
                        // Intentional project divergence: native 0x007CB9F0 does not check
                        // the 0x0060BA70 result and writes through EAX (null dereference on
                        // allocation failure). Returning keeps nodes already appended by
                        // earlier iterations intact without writing through a null pointer.
                        return;
                    }

                    const auto node_addr = reinterpret_cast<std::uintptr_t>(node);
                    const auto marker_addr = reinterpret_cast<std::uintptr_t>(marker);
                    write_game_value(node_addr + 0x08u, key); // 0x7CBAE9
                    write_game_value(node_addr + 0x2Cu, node_type); // 0x7CBAEC (Ghidra int-index 0xB == byte offset 0x2C)

                    const std::uint8_t node_flag =
                        (node_type == 5u || node_type == 6u || node_type == 7u ||
                         node_type == 0x0Au || node_type == 0x0Bu || node_type == 0x0Cu)
                            ? std::uint8_t{2u}
                            : std::uint8_t{4u};
                    write_game_value(node_addr + 0x2Du, node_flag); // 0x7CBAEF..0x7CBC05 (flag set before tail link)

                    // Marker words: [0x10..0x12] = matrix m41/m42/m43, [0x0C..0x0E] = matrix m31/m32/m33.
                    write_game_value(node_addr + 0x10u, read_game_value<std::uint32_t>(marker_addr + 0x40u)); // 0x7CBBC5..0x7CBBCC
                    write_game_value(node_addr + 0x14u, read_game_value<std::uint32_t>(marker_addr + 0x44u)); // 0x7CBBCF..0x7CBBD2
                    write_game_value(node_addr + 0x18u, read_game_value<std::uint32_t>(marker_addr + 0x48u)); // 0x7CBBD5..0x7CBBD8
                    write_game_value(node_addr + 0x1Cu, std::uint32_t{0u}); // 0x7CBBDB
                    write_game_value(node_addr + 0x20u, read_game_value<std::uint32_t>(marker_addr + 0x30u)); // 0x7CBBE2..0x7CBBE5
                    write_game_value(node_addr + 0x24u, read_game_value<std::uint32_t>(marker_addr + 0x34u)); // 0x7CBBE8..0x7CBBEB
                    write_game_value(node_addr + 0x28u, read_game_value<std::uint32_t>(marker_addr + 0x38u)); // 0x7CBBEE..0x7CBBFB

                    // Tail-insert into intrusive list: sentinel = owner+0x458, tail pointer at sentinel+0x04.
                    const auto sentinel = owner + 0x458u; // 0x7CBBF5
                    const auto old_tail = read_game_value<std::uintptr_t>(sentinel + 0x04u); // 0x7CBBFE
                    write_game_value(old_tail, node_addr); // 0x7CBC01
                    write_game_value(sentinel + 0x04u, node_addr); // 0x7CBC03
                    write_game_value(node_addr + 0x04u, old_tail); // 0x7CBC06
                    write_game_value(node_addr + 0x00u, sentinel); // 0x7CBC09
                }
            }

            --slot_counter; // 0x7CBC25
            slot_index -= 5; // 0x7CBC26
        } while (slot_index >= 0); // 0x7CBC29..0x7CBC2D
    }

    // 0x007CB6F0 (image base 0x00400000), __thiscall (ECX=owner), no arguments, 226 instructions.
    // Evidence: ev_4eead21eef48a5e1a58412861d74efe8b9b64343626200994dd39d5328282d2f (rea-temp/native_007cb6f0.txt).
    // Recomputes four per-corner light scalars from accessor table (+0x324C), index (+0x14F8) and tuning slots.
    // Helpers: 0x00461B40 __thiscall count = word[ECX+2]; 0x00678410 __cdecl returns static zero buffer 0x00A989D8 (size arg ignored);
    // 0x00471050 __cdecl hashes "PARTID_UPGRADE_GROUP" (0x009F1730), return ignored. Not wired into existing call paths.
    void vehicle_render_conn::point_owner::update_light_scalars()
    {
        const auto owner = reinterpret_cast<std::uintptr_t>(this);

        // 0x7CB6F7..0x7CB71B: no active light state -> zero +0x460..+0x46C and return.
        if (read_game_value<std::uint32_t>(owner + 0x3F4u) == 0u)
        {
            write_game_value(owner + 0x460u, 0.0f);
            write_game_value(owner + 0x464u, 0.0f);
            write_game_value(owner + 0x468u, 0.0f);
            write_game_value(owner + 0x46Cu, 0.0f);
            return;
        }

        // 0x7CB71C..0x7CB762: optional PARTID_UPGRADE_GROUP probes from settings (+0x3F0), results ignored.
        const auto settings = read_game_value<std::uintptr_t>(owner + 0x3F0u);
        const auto part_a = settings != 0u ? read_game_value<std::uintptr_t>(settings + 0x1A4u) : 0u; // 0x7CB726
        const auto part_b = settings != 0u ? read_game_value<std::uintptr_t>(settings + 0x1A8u) : 0u; // 0x7CB736
        if (part_a != 0u)
        {
            call_function<void(__cdecl*)(const char*)>(0x00471050)(reinterpret_cast<const char*>(0x009F1730u)); // 0x7CB744..0x7CB74E
        }
        if (part_b != 0u)
        {
            call_function<void(__cdecl*)(const char*)>(0x00471050)(reinterpret_cast<const char*>(0x009F1730u)); // 0x7CB755..0x7CB75F
        }

        // 0x7CB762..0x7CB9D2: four scalar iterations (iter=0..3).
        for (std::uint32_t iter = 0u; iter < 4u; ++iter)
        {
            const std::uint32_t local_1c = iter * 0x10u; // 0x7CB76B/0x7CB9BC
            const auto dst = owner + 0x460u + iter * 4u;
            const auto base = read_game_value<std::uintptr_t>(owner + 0x324Cu); // 0x7CB794
            const bool rear_pair = iter > 1u; // 0x7CB79C..0x7CB7A2 (SETGE 2)

            // 0x7CB7A4..0x7CB7CC: base + 0x10 + local_1c block, selected by count(base); *dst = -src[+4].
            const auto src_count = call_function<std::uint16_t(__thiscall*)(std::uintptr_t)>(0x00461B40)(base); // 0x7CB7A6
            const auto src = iter < static_cast<std::uint32_t>(src_count)
                ? (base + 0x10u + local_1c) // 0x7CB7B5
                : call_function<std::uintptr_t(__cdecl*)(std::uint32_t)>(0x00678410)(0x10u); // 0x7CB7BD
            const float negated_src = -read_game_value<float>(src + 0x04u); // 0x7CB7C7..0x7CB7CC
            write_game_value(dst, negated_src);

            const auto index = read_game_value<std::uint32_t>(owner + 0x14F8u); // 0x7CB7CE: native reads after writing *dst

            // 0x7CB7D4..0x7CB87C: byte delta from accessor table, scaled by 0.001f (0x009C28C8), sign flipped when *dst <= 0.0f.
            std::int32_t raw = 0;
            if (!rear_pair)
            {
                const auto override_front = read_game_value<std::uint32_t>(0x00B74C44u); // 0x7CB7D6
                if (override_front != 0u)
                {
                    raw = static_cast<std::int32_t>(override_front); // 0x7CB7DF
                }
                else
                {
                    const auto front_base = read_game_value<std::uintptr_t>(owner + 0x324Cu); // 0x7CB7E5
                    const auto front_count = call_function<std::uint16_t(__thiscall*)(std::uintptr_t)>(0x00461B40)(front_base + 0x12Eu); // 0x7CB7EB..0x7CB7F1
                    if (index < static_cast<std::uint32_t>(front_count))
                    {
                        raw = static_cast<std::int32_t>(read_game_value<std::uint8_t>(front_base + 0x136u + index)); // 0x7CB7FA..0x7CB804
                    }
                    else
                    {
                        const auto fallback = call_function<std::uintptr_t(__cdecl*)(std::uint32_t)>(0x00678410)(1u); // 0x7CB80C
                        raw = static_cast<std::int32_t>(read_game_value<std::uint8_t>(fallback)); // 0x7CB811
                    }
                }
            }
            else
            {
                const auto override_rear = read_game_value<std::uint32_t>(0x00B74C48u); // 0x7CB81D
                if (override_rear != 0u)
                {
                    raw = static_cast<std::int32_t>(override_rear); // 0x7CB826
                }
                else
                {
                    const auto rear_base = read_game_value<std::uintptr_t>(owner + 0x324Cu); // 0x7CB82C
                    const auto rear_count = call_function<std::uint16_t(__thiscall*)(std::uintptr_t)>(0x00461B40)(rear_base + 0x120u); // 0x7CB832..0x7CB838
                    if (index < static_cast<std::uint32_t>(rear_count))
                    {
                        raw = static_cast<std::int32_t>(read_game_value<std::uint8_t>(rear_base + 0x128u + index)); // 0x7CB841
                    }
                    else
                    {
                        const auto fallback = call_function<std::uintptr_t(__cdecl*)(std::uint32_t)>(0x00678410)(1u); // 0x7CB84C
                        raw = static_cast<std::int32_t>(read_game_value<std::uint8_t>(fallback)); // 0x7CB854
                    }
                }
            }

            float delta = static_cast<float>(raw) * 0.001f; // 0x7CB85F..0x7CB869, scale 0x009C28C8
            const float current = read_game_value<float>(dst); // 0x7CB869
            if (!(current > 0.0f)) // 0x7CB86B..0x7CB878: FCOMP 0.0f (0x009C248C), negate when <= 0.0f or unordered
            {
                delta = -delta;
            }
            write_game_value(dst, current + delta); // 0x7CB87A..0x7CB87C

            // 0x7CB87E..0x7CB8C8: f1/f2 from owner tuning pairs, f4 from base+0xEC+iter*4 bounded by count(base+0xE4).
            const auto tuning_base = read_game_value<std::uintptr_t>(owner + 0x324Cu); // 0x7CB87E
            const float f1 = read_game_value<float>(owner + 0x470u + (rear_pair ? 4u : 0u)); // 0x7CB884
            const float f2 = read_game_value<float>(owner + 0x478u + (rear_pair ? 4u : 0u)); // 0x7CB895
            const auto f4_count = call_function<std::uint16_t(__thiscall*)(std::uintptr_t)>(0x00461B40)(tuning_base + 0xE4u); // 0x7CB88B..0x7CB8A0
            const auto f4_addr = iter < static_cast<std::uint32_t>(f4_count)
                ? (tuning_base + 0xECu + iter * 4u) // 0x7CB8AB..0x7CB8B8
                : call_function<std::uintptr_t(__cdecl*)(std::uint32_t)>(0x00678410)(4u); // 0x7CB8BC
            const float f4 = read_game_value<float>(f4_addr); // 0x7CB8C8

            // 0x7CB8CA..0x7CB91B: f3 from pair base+0x68+index*8, selected by count(base+0x60); front uses +0, rear uses +4.
            const auto pair_base = read_game_value<std::uintptr_t>(owner + 0x324Cu); // 0x7CB8CA
            const auto pair_count = call_function<std::uint16_t(__thiscall*)(std::uintptr_t)>(0x00461B40)(pair_base + 0x60u); // 0x7CB8D9..0x7CB8DE / 0x7CB8FF
            const auto pair_addr = index < static_cast<std::uint32_t>(pair_count)
                ? (pair_base + 0x68u + index * 8u) // 0x7CB8E7 / 0x7CB908
                : call_function<std::uintptr_t(__cdecl*)(std::uint32_t)>(0x00678410)(8u); // 0x7CB8F3 / 0x7CB910
            const float f3 = read_game_value<float>(pair_addr + (rear_pair ? 4u : 0u)); // 0x7CB8E7 / 0x7CB918

            // 0x7CB91F..0x7CB954: f5 = real block[+0x1C + local_1c] (no bounds check / no fallback), native reloads base.
            const auto block_base = read_game_value<std::uintptr_t>(owner + 0x324Cu); // 0x7CB91F
            const float f5 = read_game_value<float>(block_base + 0x1Cu + local_1c); // 0x7CB929..0x7CB954 (reads block[3])

            // 0x7CB933..0x7CB9B8: output ratios; default 1.0f when denominator/product is <= 0.0f or unordered.
            const float product = f3 * f4; // 0x7CB91B, 0x7CB92F
            if (!(f1 > 0.0f) || !(product > 0.0f)) // 0x7CB93E..0x7CB96C
            {
                write_game_value(owner + 0x480u + iter * 4u, 1.0f); // 0x7CB97B
            }
            else
            {
                write_game_value(owner + 0x480u + iter * 4u, product / f1); // 0x7CB96E..0x7CB976
            }

            if (!(f2 > 0.0f) || !(f5 > 0.0f)) // 0x7CB982..0x7CB9A2
            {
                write_game_value(owner + 0x490u + iter * 4u, 1.0f); // 0x7CB9B1
            }
            else
            {
                write_game_value(owner + 0x490u + iter * 4u, f5 / f2); // 0x7CB9A4..0x7CB9AC
            }
        }

        // 0x7CB9DC..0x7CB9E2: clear trailing accumulators.
        write_game_value(owner + 0x4A0u, 0.0f);
        write_game_value(owner + 0x4A4u, 0.0f);
    }

    // 0x007CBC40 (image base 0x00400000), __thiscall (ECX=owner), 7 stack args, RET 0x1C.
    // Evidence: ev_683b3f51120e03bad8e39a041f757f0071901c427097c9a0b84f3707e6c7fdc9 (rea-temp/native_007cbc40.txt).
    // Standalone reconstruction. Live vehicle passes still use the native entry.
    void vehicle_render_conn::point_owner::flare_submission_body(std::uintptr_t context, const vector3* position,
        const matrix4x4* transform, std::uint32_t mode_mask, std::uint32_t reflection_flag,
        std::uint32_t node_mask, std::uint32_t fallback_flag)
    {
        const auto owner = reinterpret_cast<std::uintptr_t>(this);

        // 0x7CBC49..0x7CBC91: optional camera-mover gate through intrusive list at context+0x44.
        const auto head = context + 0x44u;
        const auto candidate = read_game_value<std::uintptr_t>(head);
        if (candidate != head && candidate != 0u && candidate != 4u)
        {
            const auto entry = candidate - 4u;
            const auto cv = call_function<std::uint8_t(__thiscall*)(std::uintptr_t)>(
                read_game_value<std::uintptr_t>(read_game_value<std::uintptr_t>(entry) + 0x2Cu))(entry);
            if (cv == 0u && read_game_value<std::uintptr_t>(read_game_value<std::uintptr_t>(owner + 0x3F0u) + 0x478u) == 0u)
            {
                return;
            }
        }

        // 0x7CBC97..0x7CBCB1: phase = (float)(FUN_0075CF60() + owner+0x33C).
        const float phase = static_cast<float>(call_function<long double(__cdecl*)()>(0x0075CF60)() +
            static_cast<long double>(read_game_value<float>(owner + 0x33Cu)));

        // 0x7CBCA2..0x7CBD11: frame-pool slot reservation and transform/position copy.
        const auto slot = read_game_value<std::uintptr_t>(0x00A8FF34u);
        const auto next = slot + 0x40u;
        if (read_game_value<std::uintptr_t>(0x00A8FF38u) <= next)
        {
            write_game_value(0x00A8FF44u, 1u);
            write_game_value(0x00A8FF48u, read_game_value<std::uint32_t>(0x00A8FF48u) + 0x40u);
            return;
        }
        if (slot == 0u)
        {
            write_game_value(0x00A8FF34u, next);
            return;
        }
        write_game_value(0x00A8FF34u, next);
        call_function<void(__cdecl*)(std::uintptr_t, const matrix4x4*)>(0x0044B400)(slot, transform);
        write_game_value(slot + 0x30u, position->x);
        write_game_value(slot + 0x34u, position->y);
        write_game_value(slot + 0x38u, position->z);
        write_game_value(slot + 0x3Cu, 1.0f);

        // 0x7CBD11..0x7CBD31: distance gate source.
        const auto d = read_game_value<std::uintptr_t>(0x00B4B054u);
        const std::uint32_t gate_val = (d == 0x00B4B054u || d == 0u || (d - 4u) == 0u) ? fallback_flag : 1u;

        // 0x7CBD34..0x7CBDD8: reflection camera proximity/depth gate and optional FUN_007BE170.
        if (reflection_flag != 0u && gate_val != 0u)
        {
            const float limit = (read_game_value<std::uint32_t>(0x00B4D964u) == 0u) ? 10.0f : 100.0f; // 009C6BF0 / 009EEFBC
            const auto camera = read_game_value<std::uintptr_t>(context + 0x40u);
            const float dx = read_game_value<float>(camera + 0x40u) - position->x;
            const float dy = read_game_value<float>(camera + 0x44u) - position->y;
            const float dz = read_game_value<float>(camera + 0x48u) - position->z;
            if (std::sqrt(dx * dx + dy * dy + dz * dz) < 200.0f && // 009CBBA0
                position->z < read_game_value<float>(camera + 0x48u) - limit &&
                read_game_value<std::uint32_t>(0x00B4D964u) == 0u)
            {
                return;
            }
            const auto owner_flags = read_game_value<std::uint32_t>(owner + 0x30C0u);
            if ((owner_flags & 3u) == 3u)
            {
                call_function<void(__thiscall*)(std::uintptr_t, std::uintptr_t, std::uintptr_t, std::uint32_t)>(0x007BE170)(
                    owner, context, slot, 0u);
            }
        }

        // 0x7CBDD8..0x7CBDF9: hidden-counter increment.
        const auto owner_3f4 = read_game_value<std::uintptr_t>(owner + 0x3F4u);
        if (owner_3f4 != 0u &&
            read_game_value<std::int32_t>(owner_3f4 + 0x94u) == 1 &&
            (read_game_value<std::uint32_t>(owner + 0x30C0u) & 0x1000u) != 0u)
        {
            write_game_value(context + 0x68u, read_game_value<std::int32_t>(context + 0x68u) + 1);
        }

        // 0x7CBDFC..0x7CBE2D: LOD gate.
        // 0x007CBE02 loads the view into ECX. The callee pops the point and radius.
        using projected_size = std::int32_t(__thiscall*)(std::uintptr_t, const vector3*, float);
        const auto radius = read_game_value<float>(owner + 0x30D8u);
        const auto lod = call_function<projected_size>(0x00559C60)(context, position, radius);
        // Mode 3 only round-trips the integer through FILD and _ftol2.
        // Preserve the mode query without narrowing the value to float.
        call_function<std::int32_t(__cdecl*)()>(0x0070FB50)();
        if (lod < read_game_value<std::int32_t>(context + 0x2Cu))
        {
            return;
        }

        // 0x7CBE33..0x7CBE4B: visibility/clip test (thunk 0x00559BD0 -> 0x0071B630).
        if (call_function<std::int32_t(__thiscall*)(std::uintptr_t, std::uintptr_t, std::uintptr_t, std::uintptr_t)>(0x00559BD0)(
                context, owner + 0x370u, owner + 0x380u, slot) == 0)
        {
            return;
        }

        // 0x7CBE51..0x7CBE6C: filter code from owner+0x3F0 table.
        const auto table = read_game_value<std::uintptr_t>(owner + 0x3F0u);
        const auto filter_code = read_game_value<std::int32_t>(
            read_game_value<std::uintptr_t>(table) * 0xD0u + read_game_value<std::uintptr_t>(0x00B74CCCu) + 0x94u);

        // 0x7CBE6C..0x7CBEA3: local state initialization.
        const bool filter_is_two = (filter_code == 2);
        flare_channels channels{};
        if (!read_game_value<std::uint32_t>(0x00B4D964))
        {
            channels.head_a = channels.head_b = 1.0f;
        }
        channels.brake_a = channels.brake_b = 0.5f;

        // 0x7CBEA3..0x7CBF36: mode_mask OR from globals.
        std::uint32_t mode = mode_mask;
        if (read_game_value<std::uint32_t>(0x00B74C14u) != 0u) mode |= 1u;
        if (read_game_value<std::uint32_t>(0x00B74C1Cu) != 0u) mode |= 2u;
        if (read_game_value<std::uint32_t>(0x00B74C24u) != 0u) mode |= 4u;
        if (read_game_value<std::uint32_t>(0x00B74C18u) != 0u) mode |= 8u;
        if (read_game_value<std::uint32_t>(0x00B74C20u) != 0u) mode |= 0x10u;
        if (read_game_value<std::uint32_t>(0x00B74C28u) != 0u) mode |= 0x20u;

        // 0x7CBF36..0x7CC0FB: intensity/phase banks from mode and owner flags (uVar1=owner+0x30C0, uVar3_30c4=owner+0x30C4).
        if ((mode & 1u) != 0u)
        {
            channels.head_a = channels.head_a + 1.0f; // 009C2478
            channels.head_b = channels.head_b + 1.0f; // 009C2478
        }
        else if ((mode & 8u) != 0u)
        {
            channels.head_a = 0.0f;
            channels.head_b = 0.0f;
        }
        else
        {
            const auto enabled = read_game_value<std::uint32_t>(owner + 0x30C0u);
            const auto disabled = read_game_value<std::uint32_t>(owner + 0x30C4u);
            if ((enabled & 1u) != 0u) channels.head_a = 1.0f;
            if ((disabled & 1u) != 0u) channels.head_a = 0.0f;
            if ((enabled & 2u) != 0u) channels.head_b = 1.0f;
            if ((disabled & 2u) != 0u) channels.head_b = 0.0f;
        }

        const auto enabled = read_game_value<std::uint32_t>(owner + 0x30C0u);
        const auto disabled = read_game_value<std::uint32_t>(owner + 0x30C4u);
        const bool reverse_enabled = (enabled & 0x40u) != 0u;
        const bool reverse_disabled = (disabled & 0x40u) != 0u;
        if (reverse_enabled) channels.reverse_a = 1.0f;
        if (reverse_disabled) channels.reverse_a = 0.0f;
        if (reverse_enabled) channels.reverse_b = 1.0f;
        if (reverse_disabled) channels.reverse_b = 0.0f;

        if ((mode & 2u) != 0u)
        {
            channels.brake_a = 1.5f;
            channels.brake_c = 1.0f;
            channels.brake_b = 1.5f;
        }
        else if ((mode & 0x10u) != 0u)
        {
            channels.brake_a = 0.0f;
            channels.brake_b = 0.0f;
            channels.brake_c = 0.0f;
        }
        else
        {
            if ((enabled & 0x8u) != 0u) channels.brake_a = 16.5f;
            if ((disabled & 0x8u) != 0u) channels.brake_a = 0.0f;
            if ((enabled & 0x10u) != 0u) channels.brake_b = 16.5f;
            if ((disabled & 0x10u) != 0u) channels.brake_b = 0.0f;
            if ((enabled & 0x20u) != 0u) channels.brake_c = 16.5f;
            if ((disabled & 0x20u) != 0u) channels.brake_c = 0.0f;
        }

        if (reverse_enabled) channels.reverse_a = channels.reverse_a + 16.0f; // 009CD7A8
        if (reverse_disabled) channels.reverse_a = 0.0f;
        if ((enabled & 0x80u) != 0u) channels.reverse_b = channels.reverse_b + 16.0f; // 009CD7A8
        if ((disabled & 0x80u) != 0u) channels.reverse_b = 0.0f;

        if ((enabled & 0x1000u) != 0u) channels.red = read_game_value<float>(0x00A7323Cu);
        if ((enabled & 0x2000u) != 0u) channels.blue = read_game_value<float>(0x00A73240u);
        if ((enabled & 0x4000u) != 0u)
        {
            channels.white = read_game_value<float>(0x00A73244u);
            channels.alternate = true;
        }
        if ((disabled & 0x1000u) != 0u) channels.red = 0.0f;
        if ((disabled & 0x2000u) != 0u) channels.blue = 0.0f;
        if ((disabled & 0x4000u) != 0u) channels.white = 0.0f;

        // 0x7CC108..0x7CC11A: optional pre-pass on table+0x268.
        if (table != 0u)
        {
            const auto node_268 = read_game_value<std::uintptr_t>(table + 0x268u);
            if (node_268 != 0u)
            {
                call_function<void(__thiscall*)(std::uintptr_t)>(0x007C2890)(node_268);
            }
        }

        // 0x7CC11F..0x7CC146: phase factor and node-list walk setup.
        const float phase_factor = static_cast<float>(call_function<long double(__cdecl*)(float, std::uint32_t)>(0x007AE010)(phase, 0u));
        const auto sentinel = owner + 0x458u;
        auto node = read_game_value<std::uintptr_t>(sentinel);
        std::int32_t node_index = 0;

        // 0x7CC14B..0x7CC65A: node loop.
        while (node != sentinel)
        {
            const auto key = read_game_value<std::uint32_t>(node + 0x08u);
            auto type = read_game_value<std::uint8_t>(node + 0x2Cu);

            // 0x7CC162..0x7CC177: filter_code == 2 forces type 1 -> 2 in-node.
            if (filter_is_two && type == 1u)
            {
                write_game_value(node + 0x2Cu, std::uint8_t{2u});
                type = 2u;
            }

            // 0x7CC177..0x7CC1A4: node_mask/type filter (no node_index increment on skip).
            const bool pass_mask2 = (node_mask & 2u) == 0u || type == 1u;
            const bool pass_mask1 = (node_mask & 1u) == 0u || (type > 4u && type < 13u);
            if (pass_mask2 && pass_mask1)
            {
                const float intensity = clamp_intensity(channels.intensity(key, phase, phase_factor, node_index));

                // 0x7CC5CD..0x7CC646: submit when intensity > 0.0f.
                if (intensity > 0.0f)
                {
                    vehicle_render_conn::flare_submit_node(context, node, slot, intensity, reflection_flag, node_mask, owner);
                }

                // 0x7CC649: node_index increments only for nodes that passed mask filter.
                ++node_index;
            }

            // 0x7CC64D..0x7CC65A: advance to next node.
            node = read_game_value<std::uintptr_t>(node);
        }
    }

    void vehicle_render_conn::render_fe(const view::instance& view, bool reflection)
    {
        if (!read_game_value<std::uint32_t>(0x00A73008))
        {
            return;
        }
        using get_state = std::uint32_t(__thiscall*)(std::uintptr_t);
        if (reflection && call_function<get_state>(0x00572BA0)(read_game_value<std::uintptr_t>(0x00A97A7C)) == 5)
        {
            return;
        }
        call_function<std::uint32_t(__cdecl*)()>(0x0070FB50)();
        constexpr std::uintptr_t head = 0x00B77970;
        for (auto node = read_game_value<std::uintptr_t>(head); node != head; node = read_game_value<std::uintptr_t>(node))
        {
            const auto car = read_game_value<std::uintptr_t>(node + 0xBF8);
            if (car && read_game_value<std::uint32_t>(node + 0xE54))
            {
                render_frontend_car(node, car, view, reflection);
            }
        }
    }

    void vehicle_render_conn::render_world(const view::instance& view, bool reflection)
    {
        render_world_objects(view, reflection);

        using render = void(__thiscall*)(void*, const view::instance&);
        visit_render_objects(secondary_object_list, secondary_object_count, [&](std::uintptr_t object)
        {
            const auto table = read_game_value<std::uintptr_t>(object);
            read_game_value<render>(table + 0x50u)(reinterpret_cast<void*>(object), view);
        });
    }

    void vehicle_render_conn::render_flares(const view::instance& view, bool reflection, std::uint32_t reflection_flags)
    {
        // Preserve the existing optional update replacement. Leave unknown call sites to the native pass.
        constexpr std::uintptr_t site = 0x007CCADF;
        const auto target = site + 5u + read_game_value<std::uint32_t>(site + 1u);
        if (read_game_value<std::uint8_t>(site) != 0xE8 ||
            (target != original_update && target != reinterpret_cast<std::uintptr_t>(&update_world_car_lights)))
        {
            call_function<void(__cdecl*)(const view::instance&, std::uint32_t, std::uint32_t)>(0x007CCAD0)(view, reflection, reflection_flags);
            return;
        }
        call_function<void(__cdecl*)()>(target)();
        visit_render_objects(world_object_list, world_object_count, [&](std::uintptr_t object)
        {
            render_object_flares(object, view, reflection, reflection_flags);
        });
    }

    void __cdecl vehicle_render_conn::update_world_car_lights()
    {
        const auto profile_count = read_game_value<std::uint32_t>(car_light_profile_count);
        if (profile_count > 2u)
        {
            call_function<void(__cdecl*)()>(original_update)();
            return;
        }
        if (profile_count == 0u)
        {
            return;
        }

        const auto objects = read_game_value<std::uint32_t>(world_object_list);
        const auto object_count = read_game_value<std::uint32_t>(world_object_count);
        const auto head_scale = read_game_value<float>(headlight_direction_scale);
        const auto tail_scale = read_game_value<float>(taillight_direction_scale);

        for (std::uint32_t object_index = 0; object_index < object_count; ++object_index)
        {
            const auto object = read_game_value<std::uint32_t>(objects + object_index * sizeof(std::uint32_t));
            if (read_game_value<std::uint8_t>(object + 0x60u) != 0u ||
                read_game_value<std::uint32_t>(object + 0x24u) != 3u)
            {
                continue;
            }

            const auto record_base = read_game_value<std::uint32_t>(object + 0x40u);
            if (record_base == 0u)
            {
                continue;
            }

            const auto matrix = read_game_value<std::uint32_t>(object + 0x30u);
            if (matrix == 0u)
            {
                continue;
            }

            const auto headlight_color = read_game_value<std::uint32_t>(record_base + 0x14E4u);
            const auto tx = read_game_value<float>(matrix + 0x30u);
            const auto ty = read_game_value<float>(matrix + 0x34u);
            const auto tz = read_game_value<float>(matrix + 0x38u);

            for (std::uint32_t index = 0; index < profile_count; ++index)
            {
                const auto record = record_base + car_light_records_offset + index * sizeof(light::dynamic);
                const auto instance = record + car_light_instance_offset;
                const auto scale = index == 0u ? head_scale : tail_scale;
                const float dx = scale * read_game_value<float>(matrix + 0x00u);
                const float dy = scale * read_game_value<float>(matrix + 0x04u);
                const float dz = scale * read_game_value<float>(matrix + 0x08u);
                const float offset = read_game_value<float>(offset_table + index * sizeof(float));
                const float px = offset * dx + tx;
                const float py = offset * dy + ty;
                const float pz = offset * dz + tz;
                const float far_end = static_cast<float>(read_game_value<std::uint16_t>(far_end_table + index * sizeof(std::uint16_t)));
                const std::uint32_t color = index == 0u
                    ? headlight_color
                    : read_game_value<std::uint32_t>(color_table + index * sizeof(std::uint32_t));
                const std::uint32_t radius_bits = read_game_value<std::uint32_t>(radius_table + index * sizeof(std::uint32_t));
                const std::uint32_t far_start_bits = read_game_value<std::uint32_t>(far_start_table + index * sizeof(std::uint32_t));
                const std::uint32_t falloff_bits = read_game_value<std::uint32_t>(falloff_table + index * sizeof(std::uint32_t));

                write_game_value(instance + offsetof(light::instance, color), color);
                write_game_value(instance + offsetof(light::instance, radius), radius_bits);
                write_game_value(instance + offsetof(light::instance, direction) + offsetof(vector3, x), dx);
                write_game_value(instance + offsetof(light::instance, direction) + offsetof(vector3, y), dy);
                write_game_value(instance + offsetof(light::instance, direction) + offsetof(vector3, z), dz);
                write_game_value(instance + offsetof(light::instance, position) + offsetof(vector3, x), px);
                write_game_value(instance + offsetof(light::instance, position) + offsetof(vector3, y), py);
                write_game_value(instance + offsetof(light::instance, position) + offsetof(vector3, z), pz);
                write_game_value(instance + offsetof(light::instance, far_start), far_start_bits);
                write_game_value(instance + offsetof(light::instance, far_end), far_end);
                write_game_value(instance + offsetof(light::instance, falloff), falloff_bits);
                write_game_value(instance + offsetof(light::instance, section_number), std::uint16_t{0});
            }
        }
    }
}
