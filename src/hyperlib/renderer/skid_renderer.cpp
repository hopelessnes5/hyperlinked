#include <hyperlib/renderer/effect.hpp>
#include <hyperlib/renderer/skid_renderer.hpp>

namespace hyper
{
    namespace
    {
        // 0x0079D6A0 (ev_1a8936c7..., 0x79D6A0..0x79D73C): circular intrusive
        // list anchored at 0x00B70648, with a saved next pointer so move-to-head
        // does not disturb the traversal. Node and helper semantics are unknown.
        auto& skid_head = *reinterpret_cast<std::uintptr_t*>(0x00B70648);
        auto& skid_time = *reinterpret_cast<std::uint32_t*>(0x00A62F00);
        constexpr std::uintptr_t skid_sentinel = 0x00B70648u;
    }

    void skid_renderer::render(const view::instance& view)
    {
        effect_world_prelit::instance->set_current_pass(0u);

        std::uintptr_t node = skid_head;
        if (node != skid_sentinel)
        {
            while (true)
            {
                // Read next before any call or relink, as MOV EAX,[ESI] at 0x79D6C0.
                const std::uintptr_t next = *reinterpret_cast<const std::uintptr_t*>(node);
                const std::uint32_t* const bounds = reinterpret_cast<const std::uint32_t*>(node + 0x30u);
                const std::uint32_t* const extents = reinterpret_cast<const std::uint32_t*>(node + 0x40u);

                const std::int32_t count = call_function<std::int32_t(__thiscall*)(
                    const view::instance&, const std::uint32_t*, const std::uint32_t*)>(0x00559D00)(view, bounds, extents);
                if (count > 10)
                {
                    const std::int32_t visible = call_function<std::int32_t(__thiscall*)(
                        const view::instance&, const std::uint32_t*, const std::uint32_t*, std::uint32_t)>(0x00559BD0)(
                            view, bounds, extents, 0u);
                    if (visible != 0)
                    {
                        const std::uint32_t now = skid_time;
                        const std::int32_t delta = static_cast<std::int32_t>(
                            now - *reinterpret_cast<const std::uint32_t*>(node + 0x14u));
                        if (delta > 0x12C)
                        {
                            const std::uintptr_t prev = *reinterpret_cast<const std::uintptr_t*>(node + 0x4u);
                            *reinterpret_cast<std::uint32_t*>(node + 0x14u) = now;
                            *reinterpret_cast<std::uintptr_t*>(prev) = next;
                            *reinterpret_cast<std::uintptr_t*>(next + 0x4u) = prev;

                            const std::uintptr_t old_head = skid_head;
                            skid_head = node;
                            *reinterpret_cast<std::uintptr_t*>(old_head + 0x4u) = node;
                            *reinterpret_cast<std::uintptr_t*>(node + 0x4u) = skid_sentinel;
                            *reinterpret_cast<std::uintptr_t*>(node) = old_head;
                        }

                        call_function<void(__cdecl*)(const view::instance&, std::uintptr_t)>(0x0079D5A0)(view, node);
                    }
                }

                node = next;
                if (node == skid_sentinel)
                {
                    break;
                }
            }
        }

        effect_world_prelit::instance->finalize();
    }
}
