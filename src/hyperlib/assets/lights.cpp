#include <hyperlib/assets/lights.hpp>

#include <cstdio>
#include <cstring>

namespace hyper
{
    auto light::prepare_car_lights(dynamic_pack& pack, dynamic* records, std::size_t capacity,
        const char* car_name, color32 headlight_color) -> bool
    {
        // 0x007BEE10 uses inline records. Reject insufficient caller storage before linking anything.
        const auto count = *reinterpret_cast<const std::uint32_t*>(0x00A732A0);
        // Two name pointers fit before the count. A larger caller buffer cannot extend that table.
        constexpr std::size_t profile_count = 2u;
        if (count > profile_count || count > capacity || (count != 0u && (records == nullptr || car_name == nullptr)))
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

            // The initializer leaves the key and section number untouched.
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
        dynamic_pack::list.add(&pack);
        return true;
    }

    void light::detach_car_lights(dynamic_pack& pack)
    {
        // 0x007D5280 unlinks the package first (0x00746210), then the inline lights.
        // Our caller owns every record. Use the registered list even if the profile count changed.
        dynamic_pack::list.remove(&pack);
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
