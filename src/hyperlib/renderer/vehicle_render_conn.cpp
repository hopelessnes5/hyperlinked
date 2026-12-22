#include <hyperlib/renderer/vehicle_render_conn.hpp>
#include <hyperlib/assets/lights.hpp>
#include <cstddef>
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

        template <typename Visitor>
        void visit_render_objects(std::uintptr_t list, std::uintptr_t count, Visitor visit)
        {
            // Both native loops retain the cursor but reload the end after each virtual call.
            // Only the first pass reads its initial count before the array base.
            const bool count_first = list == world_object_list;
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
            });
        }
    }

    void vehicle_render_conn::render_fe(const view::instance& view, bool reflection)
    {
        call_function<void(__cdecl*)(const view::instance&, std::uint32_t)>(0x007E0F00)(view, reflection);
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
        call_function<void(__cdecl*)(const view::instance&, std::uint32_t, std::uint32_t)>(0x007CCAD0)(view, reflection, reflection_flags);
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
