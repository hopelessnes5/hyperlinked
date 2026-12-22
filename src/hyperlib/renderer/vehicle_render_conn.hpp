#pragma once

#include <hyperlib/shared.hpp>
#include <hyperlib/renderer/view.hpp>

namespace hyper
{
    class vehicle_render_conn
    {
    public:
        // Native lists at owner + 0x4A8 use a single forward link and a cached tail.
        struct point_list
        {
            std::uintptr_t first;
            std::uintptr_t last;

            void clear();
        };

        // Native owner only. The optional input is an array of four padded points.
        struct point_owner
        {
            point_owner() = delete;
            void initialize_points(const vector4* points);

            // 0x007CB9F0 (image base 0x00400000), __thiscall, no arguments.
            // Builds the owner's position-marker node list at +0x458/+0x45C from tagged model slots.
            // Not wired into existing call paths.
            void collect_position_marker_nodes();
        };

        static void render_fe(const view::instance& view, bool reflection);

        static void render_world(const view::instance& view, bool reflection);

        static void render_flares(const view::instance& view, bool reflection, std::uint32_t reflection_flags);

        // Rebuild the two per-car light records from the live world-object list.
        static void __cdecl update_world_car_lights();
    };

    ASSERT_SIZE(vehicle_render_conn::point_list, 0x08);
}
