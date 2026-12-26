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
        // phase counter 0x00B77B70 = (old + 1) % [0x00A73250] for the four pulse keys
        // (0x7CC226/2C8/380/534, not for 0x28CD78F5), and
        // must skip the node / submit according to the 0.0f result. Not wired into existing
        // call paths.
        static auto flare_pulse_intensity(std::uint32_t key, float base, float phase,
            float period_a, float period_b, float offset, float& pulsed_state) -> float;

        // 0x007CBC40 (image base 0x00400000), per-node intensity selection for the confirmed key set.
        // Evidence: ev_683b3f51120e03bad8e39a041f757f0071901c427097c9a0b84f3707e6c7fdc9 (rea-temp/native_007cbc40.txt).
        // Reuses flare_pulse_intensity for pulse keys (41489594, 1E4150B4, 6A52A241, E662C161, 28CD78F5).
        // Caller responsibilities (not performed here): advance 00B77B70 = (old + 1) % [00A73250]
        // for pulse keys 0x41489594/0x1E4150B4/0x6A52A241/0xE662C161 and for 0xB4348DBA
        // (0x7CC207/2A8/361/428/51E), but NOT for 0x28CD78F5 or the direct/conditional keys;
        // advance 00B77B6C = (old + 1) % [00A73250] only for 0xB4348DBA (0x7CC45E).
        // Node type/mask filtering and the final 0x0074D330 submission / node skip stay with the caller.
        // Not wired into existing call paths.
        static auto flare_node_intensity(std::uint32_t key, float phase, float phase_factor, bool use_alt_gate,
            std::int32_t node_index, float period_a, float period_b, float offset_a, float offset_b,
            float direct_54, float direct_58, float direct_5c, float direct_48, float direct_4c,
            float direct_64, float direct_60, float state_50, float state_44, float state_3c,
            float& pulsed_state_50, float& pulsed_state_44) -> float;

        // 0x0074D330 (image base 0x00400000), 10-argument __cdecl flare submission.
        // Evidence: 0x7CC641 CALL + ADD ESP,0x28 in 0x007CBC40; detour in patches/renderer/flare_renderer.cpp:20-56.
        // mode_flag is param_5 and node_mask is param_6 from the 0x007CBC40 caller; owner is in_ECX.
        // Not wired into existing call paths.
        static void flare_submit_node(std::uintptr_t context, std::uintptr_t node, std::uintptr_t slot,
            float intensity, std::uint32_t mode_flag, std::uint32_t node_mask, std::uintptr_t owner);
    };

    ASSERT_SIZE(vehicle_render_conn::point_list, 0x08);
}
