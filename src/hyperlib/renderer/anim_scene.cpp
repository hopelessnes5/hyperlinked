#include <hyperlib/renderer/anim_scene.hpp>

namespace hyper
{
    namespace
    {
        // Virtual slot +0x5C of [0x00B4D964] in 0x00456070 (ev_5c3b5f27...).
        auto get_anim_scene(void* manager) -> void*
        {
            const std::uintptr_t vtable = *reinterpret_cast<const std::uintptr_t*>(manager);
            const auto method = *reinterpret_cast<void*(__thiscall* const*)(void*)>(vtable + 0x5Cu);
            return method(manager);
        }

        // 0x00455C00 (ev_adad52c5...): __thiscall with two stack arguments, RET 0x8.
        void render_anim_scene(void* context, const view::instance& view, std::uint32_t flags)
        {
            call_function<void(__thiscall*)(void*, const view::instance&, std::uint32_t)>(0x00455C00)(
                context, view, flags & 0x1000u);
        }
    }

    void anim_scene::render(const view::instance& view, std::uint32_t flags)
    {
        void* const manager = *reinterpret_cast<void**>(0x00B4D964);
        if (manager != nullptr)
        {
            void* const scene = get_anim_scene(manager);
            if (scene != nullptr)
            {
                render_anim_scene(scene, view, flags);
            }
            return;
        }

        void* const fallback = *reinterpret_cast<void**>(0x00A84370);
        if (fallback != nullptr)
        {
            render_anim_scene(fallback, view, flags);
        }
    }
}
