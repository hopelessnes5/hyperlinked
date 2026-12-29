#include <hyperlib/assets/scenery.hpp>
#include <hyperlib/streamer/sections.hpp>
#include <hyperlib/streamer/track_path.hpp>
#include <hyperlib/world/world.hpp>

namespace hyper
{
    void world::init()
    {
        call_function<void(__cdecl*)()>(0x007BBE70)();
    }

    void world::init_visible_zones(geometry::model*& boundary_model)
    {
        if (boundary_model == nullptr && geometry::model::pool != nullptr)
        {
            boundary_model = geometry::model::pool->construct(hashing::bin_const("MARKER_BOUNDARY"));
        }
    }

    void world::notify_sky_loader()
    {
        // 0x007AF8F0 (ev_6b626baf..., 0x7AF8F0..0x7AF989): gate, unsigned
        // threshold swap of two constants between the first two calls, then
        // -1.0f writes around 0x0044B400. External callees remain native.
        if (*reinterpret_cast<const std::uint32_t*>(0x00A73358) == 0u)
        {
            return;
        }

        const std::uint32_t threshold = *reinterpret_cast<const std::uint32_t*>(0x00AB0414);
        const bool below_threshold = threshold < 0xFFFF0300u;
        const std::uint32_t first_value = below_threshold ? 0xBE43EDBBu : 0xED85BA82u;
        const std::uint32_t second_value = below_threshold ? 0xED85BA82u : 0xBE43EDBBu;

        const auto configure = call_function<void(__cdecl*)(void*, void*, std::uint32_t)>(0x007AF7F0);
        configure(reinterpret_cast<void*>(0x00B77910), reinterpret_cast<void*>(0x00B76EC0), first_value);
        configure(reinterpret_cast<void*>(0x00B76E58), reinterpret_cast<void*>(0x00B76EC0), second_value);
        configure(reinterpret_cast<void*>(0x00B77980), reinterpret_cast<void*>(0x00B76D60), 0x90F70174u);

        *reinterpret_cast<std::uint32_t*>(0x00B76D88) = 0xBF800000u;
        call_function<void(__cdecl*)(void*, void*)>(0x0044B400)(
            reinterpret_cast<void*>(0x00B76820), reinterpret_cast<void*>(0x00B76EC0));
        *reinterpret_cast<std::uint32_t*>(0x00B76848) = 0xBF800000u;
    }

    void world::enable_barrier_scenery_group(const char* name, bool flip_artwork)
    {
        if (visible_section::manager::get_group_info(name) != nullptr)
        {
            std::uint32_t key = hashing::bin(name);

            visible_section::manager::instance.enable_group(key);

            scenery::group::enable(key, flip_artwork);

            track_path::manager::instance.enable_barriers(name);
        }
    }

    void world::disable_all_scenery_groups()
    {
        for (const scenery::group* i = scenery::group::list.begin(); i != scenery::group::list.end(); i = i->next())
        {
            if (scenery::group::enabled_table[i->group_number])
            {
                i->disable_rendering();

                scenery::group::enabled_table[i->group_number] = 0;
            }
        }
    }

    void world::init_topology_and_scenery_groups()
    {
        for (const char* group : world::permanent_scenery_groups)
        {
            if (scenery::group::find(hashing::bin(group)) != nullptr)
            {
                world::enable_barrier_scenery_group(group, false);
            }
        }
    }

    void world::redo_topology_and_scenery_groups()
    {
        track_path::manager::instance.disable_all_barriers();

        visible_section::manager::instance.disable_all_groups();
        
        world::disable_all_scenery_groups();

        world::init_topology_and_scenery_groups();
    }
}
