#include <hyperlib/gameplay/g_race.hpp>
#include <hyperlib/gameplay/dal.hpp>

namespace hyper
{
    namespace
    {
        // The native race type IDs are distinct from g_race::mode.
        enum class race_type : std::int32_t
        {
            checkpoint = 6,
            drift = 11,
        };

        // Native table at 0x00A61180: 17 pairs of { name pointer, race type }. The names are
        // "circuit", "p2p", "drag", "knockout", "tollbooth", "speedtrap", "cashgrab",
        // "checkpointrace", "challenge", "speedtrapjump", "milestonejump", "driftrace",
        // "canyondrift", "canyon", "pursuittag", "pursuitknockout", "encounter", with types
        // 1, 0, 2, 3, 4, 5, 7, 6, 8, 9, 10, 11, 12, 13, 14, 15, 16 respectively.
        struct native_race_type_entry
        {
            const char* name;
            std::int32_t type;
        };

        ASSERT_SIZE(native_race_type_entry, 8);

        // 0x006136A0 (__thiscall, ECX = race type source, no stack arguments, returns EAX).
        // Evidence: ev_eec2488b86debb2e8fd0c623557eced32b42c199e4239aac60b5b23844a7beab
        // (0x6136A0..0x61370A, 107 bytes, 33 instructions).
        // Direct path: if [source+4] != 0, returns the sign-extended byte at +0x2B of that object.
        // Fallback: calls 0x0063C3C0(source), then looks up token 0x0F6BCDE1 in the object at
        // [source+8] via 0x00463A80(ECX=[source+8], 0x0F6BCDE1, 0); a null result is replaced by
        // 0x00678410(4) without a null check. The first DWORD of the result is the race name
        // string, compared with the table names by native 0x00471280 (0 means equal); the first
        // match yields its type, otherwise -1. All four helper calls remain native calls.
        std::int32_t get_race_type(void* source)
        {
            auto* const bytes = static_cast<std::uint8_t*>(source);
            auto* const direct = *reinterpret_cast<void* const*>(bytes + 4);
            if (direct != nullptr)
            {
                return *reinterpret_cast<const std::int8_t*>(static_cast<const std::uint8_t*>(direct) + 0x2B);
            }

            call_function<void(__thiscall*)(void*)>(0x0063C3C0)(source);

            auto* holder = *reinterpret_cast<void**>(bytes + 8);
            auto* descriptor = call_function<void*(__thiscall*)(void*, std::uint32_t, std::int32_t)>(0x00463A80)(
                holder, 0x0F6BCDE1u, 0);
            if (descriptor == nullptr)
            {
                descriptor = call_function<void*(__cdecl*)(std::int32_t)>(0x00678410)(4);
            }

            const auto* const name = *reinterpret_cast<const char* const*>(descriptor);
            const auto& table = *reinterpret_cast<const native_race_type_entry(*)[17]>(0x00A61180);
            const auto compare = call_function<std::int32_t(__cdecl*)(const char*, const char*)>(0x00471280);
            for (const native_race_type_entry& entry : table)
            {
                if (compare(name, entry.name) == 0)
                {
                    return entry.type;
                }
            }
            return -1;
        }

        bool matches_race_type(race_type expected)
        {
            const auto* status = g_race::status::instance;
            if (status == nullptr || status->race_type_source == nullptr)
            {
                return false;
            }

            return get_race_type(status->race_type_source) == static_cast<std::int32_t>(expected);
        }
    }

    bool g_race::status::is_drift()
    {
        return matches_race_type(race_type::drift);
    }

    bool g_race::status::is_checkpoint()
    {
        return matches_race_type(race_type::checkpoint);
    }

    bool g_race::status::is_racing()
    {
        return g_race::status::instance != nullptr && g_race::status::instance->mode == g_race::status::play_mode::racing;
    }

    bool g_race::status::is_in_pursuit()
    {
        std::int32_t in_pursuit = 0;

        dal::manager::instance.get_integer(0x2B02, in_pursuit, -1, -1, -1);

        return in_pursuit != 0;
    }
}
