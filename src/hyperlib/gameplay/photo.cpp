#include <hyperlib/gameplay/photo.hpp>

namespace hyper
{
    auto photo::mode::get_state() -> photo::state
    {
        return this->state_;
    }

    void photo::mode::take_photo()
    {
        // 0x00743380 (ev_e719486a..., 0x743380..0x743395): CALL 0x0073BD20(this),
        // load [this+0xC], store state_ = initialized, then jump to vtable slot +0
        // with ECX = [this+0xC]. Neither listener_ nor its vtable is checked.
        call_function<void(__thiscall*)(photo::mode*)>(0x0073BD20)(this);
        const std::uintptr_t base = reinterpret_cast<std::uintptr_t>(this);
        void* const target = *reinterpret_cast<void* const*>(base + 0x0Cu);
        *reinterpret_cast<std::uint32_t*>(base) = static_cast<std::uint32_t>(photo::state::initialized);
        const std::uintptr_t vtable = *reinterpret_cast<const std::uintptr_t*>(target);
        (*reinterpret_cast<void(__thiscall* const*)(void*)>(vtable))(target);
    }
}
