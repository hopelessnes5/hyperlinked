#include <hyperlib/streamer/track_path.hpp>
#include <hyperlib/assets/scenery.hpp>

namespace hyper
{
    void track_path::manager::disable_all_barriers()
    {
        for (std::uint32_t i = 0u; i < this->barrier_count; ++i)
        {
            this->barriers[i].enabled = false;
        }
    }

    void track_path::manager::enable_barriers(const char* barrier_name)
    {
        // 0x007A2390 (ev_8b4e0819..., 0x7A2390..0x7A2403): hash once, then scan
        // barrier_count entries (signed, re-read on each iteration) with stride 0x18.
        const std::uint32_t key = call_function<std::uint32_t(__cdecl*)(const char*)>(0x00471050)(barrier_name);

        for (std::int32_t i = 0; i < static_cast<std::int32_t>(this->barrier_count); ++i)
        {
            track_path::barrier& entry = this->barriers[i];
            if (entry.group_key != key)
            {
                continue;
            }

            entry.enabled = true;
            bool player_barrier = false;
            for (const scenery::group* node = scenery::group::list.begin(); node != scenery::group::list.head(); node = node->next())
            {
                if (node->key == key)
                {
                    player_barrier = node->drive_through_barrier_flag != 0u;
                    break;
                }
            }

            entry.player_barrier = player_barrier;
        }
    }

    auto track_path::manager::find_zone(const vector2* position, zone::type type, const zone* prev) -> zone*
    {
        if (position == nullptr)
        {
            return nullptr;
        }

        return call_function<zone*(__thiscall*)(manager*, const vector2*, zone::type, const zone*)>(0x0079DC60)(this, position, type, prev);
    }
}
