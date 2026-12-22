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

        bool matches_race_type(race_type expected)
        {
            const auto* status = g_race::status::instance;
            if (status == nullptr || status->race_type_source == nullptr)
            {
                return false;
            }

            const auto get_type = call_function<std::int32_t(__thiscall*)(void*)>(0x006136A0);
            return get_type(status->race_type_source) == static_cast<std::int32_t>(expected);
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
