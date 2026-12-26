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
            // The return value is the original address, even after storage release.
            auto destroy(std::uint32_t flags) -> std::uintptr_t;
            void initialize_points(const vector4* points);

            // 0x007CB9F0 (image base 0x00400000), __thiscall, no arguments.
            // Builds the owner's position-marker node list at +0x458/+0x45C from tagged model slots.
            // Not wired into existing call paths.
            void collect_position_marker_nodes();

            // 0x007CB6F0 (image base 0x00400000), __thiscall (ECX=owner), no arguments.
            // Recomputes four per-corner light scalars from the owner's accessor table (+0x324C),
            // index (+0x14F8) and tuning slots; clears +0x4A0/+0x4A4. Not wired into existing call paths.
            // Evidence: ev_4eead21eef48a5e1a58412861d74efe8b9b64343626200994dd39d5328282d2f (rea-temp/native_007cb6f0.txt).
            void update_light_scalars();

            // 0x007CBC40 (image base 0x00400000), __thiscall (ECX=owner), 7 stack args, RET 0x1C.
            // Standalone reconstruction. Live vehicle passes still use the native entry.
            // Evidence: ev_683b3f51120e03bad8e39a041f757f0071901c427097c9a0b84f3707e6c7fdc9 (rea-temp/native_007cbc40.txt).
            void flare_submission_body(std::uintptr_t context, const vector3* position, const matrix4x4* transform,
                std::uint32_t mode_mask, std::uint32_t reflection_flag, std::uint32_t node_mask,
                std::uint32_t fallback_flag);
        };

        // Views over distinct, game-owned objects. Neither operation frees its receiver.
        struct frontend_entry
        {
            frontend_entry() = delete;
            auto initialize(std::uintptr_t settings_source, std::uint32_t context) -> frontend_entry*;
            void replace_car(std::uintptr_t settings_source);
            void destroy();
        };

        struct world_object
        {
            world_object() = delete;
            auto headlight_category() const -> std::uint32_t;
            auto both_headlights_enabled() const -> bool;
            // Requires a live render owner, including after deferred selection.
            auto headlight_color() const -> std::uint32_t;
            void release_render_resources();
        };

        static void render_fe(const view::instance& view, bool reflection);

        static void render_world(const view::instance& view, bool reflection);

        static void render_flares(const view::instance& view, bool reflection, std::uint32_t reflection_flags);

        // Rebuild the two per-car light records from the live world-object list.
        static void __cdecl update_world_car_lights();

        // 0x0074D330 (image base 0x00400000), 10-argument __cdecl flare submission.
        // Evidence: 0x7CC641 CALL + ADD ESP,0x28 in 0x007CBC40; detour in patches/renderer/flare_renderer.cpp:20-56.
        // mode_flag is param_5 and node_mask is param_6 from the 0x007CBC40 caller; owner is in_ECX.
        // Not wired into existing call paths.
        static void flare_submit_node(std::uintptr_t context, std::uintptr_t node, std::uintptr_t slot,
            float intensity, std::uint32_t mode_flag, std::uint32_t node_mask, std::uintptr_t owner);
    };

    ASSERT_SIZE(vehicle_render_conn::point_list, 0x08);
}
