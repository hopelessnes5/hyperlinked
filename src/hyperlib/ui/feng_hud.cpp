#include <hyperlib/ui/feng_hud.hpp>

namespace hyper
{
    namespace
    {
        // Virtual slot +0x20 used three times by 0x005E3D60. The native code
        // does not identify a concrete class, so only the dispatch is modeled.
        auto call_hud_virtual_0x20(void* object) -> void*
        {
            const std::uintptr_t vtable = *reinterpret_cast<const std::uintptr_t*>(object);
            const auto method = *reinterpret_cast<void*(__thiscall* const*)(void*)>(vtable + 0x20u);
            return method(object);
        }
    }

    bool feng_hud::should_rvm_be_visible()
    {
        // 0x005E3D60 (ev_c1bc014b..., 0x5E3D60..0x5E3D99): checks the gate at
        // 0x00A9FF64, dereferences 0x00A9FF5C without a null check, then calls
        // vtable slot +0x20 on the object, again on the same object, and once
        // on the second result; AL selects true. The native function takes no
        // stack arguments.
        if (*reinterpret_cast<const void* const*>(0x00A9FF64) == nullptr)
        {
            return false;
        }

        void* const object = *reinterpret_cast<void**>(*reinterpret_cast<void**>(0x00A9FF5C));
        if (object == nullptr)
        {
            return false;
        }

        if (call_hud_virtual_0x20(object) == nullptr)
        {
            return false;
        }

        void* const nested = call_hud_virtual_0x20(object);
        const auto result = reinterpret_cast<std::uintptr_t>(call_hud_virtual_0x20(nested));
        return static_cast<std::uint8_t>(result) != 0u;
    }
}
