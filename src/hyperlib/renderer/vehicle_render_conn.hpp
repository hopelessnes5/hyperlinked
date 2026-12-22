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

        // 0x007CBC40 (image base 0x00400000), confirmed pulse-intensity branches only.
        // Evidence: ev_683b3f51120e03bad8e39a041f757f0071901c427097c9a0b84f3707e6c7fdc9 (rea-temp/native_007cbc40.txt).
        // `offset` is the phase offset pushed from 0x00B74C58 (keys 0x41489594/0x1E4150B4)
        // or 0x00B75074 (keys 0x6A52A241/0xE662C161); `base` is the current fStack_50/fStack_44
        // state. Updates pulsed_state only for 0x1E4150B4 and 0xE662C161; 0x41489594/0x6A52A241
        // store intensity only (0x7CC315, 0x7CC3CD). The caller must still advance the native
        // phase counter 0x00B77B70 = (old + 1) % [0x00A73250] (0x7CC226/2C8/380/534), and
        // must skip the node / submit according to the 0.0f result. Not wired into existing
        // call paths.
        static auto flare_pulse_intensity(std::uint32_t key, float base, float phase,
            float period_a, float period_b, float offset, float& pulsed_state) -> float;
    };

    ASSERT_SIZE(vehicle_render_conn::point_list, 0x08);
}
