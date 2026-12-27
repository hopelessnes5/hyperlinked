#include <hyperlib/assets/lights.hpp>

#include <cstdio>
#include <cstring>

namespace hyper
{
    namespace
    {
        constexpr std::size_t car_light_profile_count = 2u;
    }

    std::int32_t light::dynamic_pack::link(dynamic_pack* pack)
    {
        if (pack == nullptr)
        {
            return 0;
        }

        list.add(pack);
        return 1;
    }

    std::int32_t light::dynamic_pack::unlink(dynamic_pack* pack)
    {
        if (pack == nullptr)
        {
            return 0;
        }

        // The native operation only reconnects the neighbours.
        list.remove(pack);
        return 1;
    }

    auto light::prepare_car_lights(dynamic_pack& pack, dynamic* records, std::size_t capacity,
        const char* car_name, color32 headlight_color) -> bool
    {
        // 0x007BEE10 uses inline records. Reject insufficient caller storage before linking anything.
        const auto count = *reinterpret_cast<const std::uint32_t*>(0x00A732A0);
        // Two name pointers fit before the count. A larger caller buffer cannot extend that table.
        if (count > car_light_profile_count || count > capacity || (count != 0u && (records == nullptr || car_name == nullptr)))
        {
            return false;
        }

        if (pack.next_node() != nullptr || pack.prev_node() != nullptr || !pack.lights.empty())
        {
            return false;
        }

        for (std::uint32_t i = 0u; i < count; ++i)
        {
            if (records[i].next_node() != nullptr || records[i].prev_node() != nullptr)
            {
                return false;
            }
        }

        const auto names = reinterpret_cast<const char* const*>(0x00A73298);
        const auto colors = reinterpret_cast<const color32*>(0x00A7328C);
        const auto radii = reinterpret_cast<const float*>(0x00A73274);
        const auto far_starts = reinterpret_cast<const float*>(0x00B74C80);
        const auto far_ends = reinterpret_cast<const std::uint16_t*>(0x00A73294);
        // The native loop increments its index before reading the table at 0x00A73278.
        const auto falloffs = reinterpret_cast<const float*>(0x00A7327C);

        std::memset(pack.name, 0, sizeof(pack.name));
        std::memcpy(pack.name, "Car Lights", sizeof("Car Lights"));
        pack.enabled = 1u;

        for (std::uint32_t i = 0u; i < count; ++i)
        {
            dynamic& record = records[i];
            pack.lights.add(&record);
            std::snprintf(reinterpret_cast<char*>(record.name), sizeof(record.name), "%s:%s", car_name, names[i]);

            // Give project-owned records defined values for fields not written by
            // 0x007BEE10. The native constructor (0x007BDE90) only returns this.
            record.key = 0u;
            record.section_number = 0u;
            record.type = i == 0u ? type::spot_headlight : type::spot;
            record.attenuation = attenuation::far;
            record.shape = shape::circle;
            record.state = state::on;
            record.exclude_key = 0u;
            record.color = i == 0u ? headlight_color : colors[i];
            record.position = vector3(0.0f, 0.0f, 0.0f);
            record.radius = radii[i];
            record.direction = vector3(0.0f, 0.0f, 1.0f);
            record.intensity = 1.0f;
            record.far_start = far_starts[i];
            record.far_end = static_cast<float>(far_ends[i]);
            record.falloff = falloffs[i];
        }

        // 0x007461E0 appends the completed package, including the zero-record case.
        return dynamic_pack::link(&pack) != 0;
    }

    auto light::update_car_light(dynamic& record, std::size_t index,
        const matrix4x4& transform, color32 headlight_color) -> bool
    {
        // Native 0x007BF810 assumes its game-owned count fits the profile tables.
        if (index >= car_light_profile_count)
        {
            return false;
        }

        const auto colors = reinterpret_cast<const color32*>(0x00A7328C);
        const auto radii = reinterpret_cast<const float*>(0x00A73274);
        const auto headlight_direction_scale = reinterpret_cast<const float*>(0x009C2478);
        const auto taillight_direction_scale = reinterpret_cast<const float*>(0x009EEC7C);
        const auto offsets = reinterpret_cast<const float*>(0x00A73284);
        const auto far_starts = reinterpret_cast<const float*>(0x00B74C80);
        const auto far_ends = reinterpret_cast<const std::uint16_t*>(0x00A73294);
        const auto falloffs = reinterpret_cast<const float*>(0x00A7327C);

        record.color = index == 0u ? headlight_color : colors[index];
        record.radius = radii[index];
        const float scale = index == 0u ? *headlight_direction_scale : *taillight_direction_scale;
        record.direction = vector3(scale * transform.m11, scale * transform.m12, scale * transform.m13);
        const float offset = offsets[index];
        record.position = vector3(offset * record.direction.x + transform.m41,
            offset * record.direction.y + transform.m42,
            offset * record.direction.z + transform.m43);
        record.far_start = far_starts[index];
        record.far_end = static_cast<float>(far_ends[index]);
        record.falloff = falloffs[index];
        record.section_number = 0u;
        return true;
    }

    auto light::update_car_lights(dynamic_pack& pack, const matrix4x4* transforms,
        color32 headlight_color) -> bool
    {
        // The caller guarantees this live pack and its records are exclusively accessible.
        // Check the bounded list before writing any record.
        const auto* const head = pack.lights.node_end();
        const auto* node = pack.lights.node_begin();
        if (node == head)
        {
            return *head->prev_ref() == head;
        }

        if (transforms == nullptr || node == nullptr || *node->prev_ref() != head)
        {
            return false;
        }

        const auto* second = *node->next_ref();
        if (second == head)
        {
            if (*head->prev_ref() != node)
            {
                return false;
            }
        }
        else
        {
            if (second == nullptr || *second->prev_ref() != node || *second->next_ref() != head || *head->prev_ref() != second)
            {
                return false;
            }
        }

        std::size_t index = 0u;
        for (auto* current = node; current != head; current = *current->next_ref(), ++index)
        {
            auto* record = static_cast<dynamic*>(const_cast<linked_node<dynamic>*>(current));
            update_car_light(*record, index, transforms[index], headlight_color);
        }

        return true;
    }

    void light::detach_car_lights(dynamic_pack& pack)
    {
        // 0x007D5280 unlinks the package first (0x00746210), then the inline lights.
        // Our caller owns every record. Use the registered list even if the profile count changed.
        dynamic_pack::unlink(&pack);
        pack.next_node() = nullptr;
        pack.prev_node() = nullptr;

        while (!pack.lights.empty())
        {
            dynamic* record = pack.lights.remove_first();
            record->next_node() = nullptr;
            record->prev_node() = nullptr;
        }
    }
}
