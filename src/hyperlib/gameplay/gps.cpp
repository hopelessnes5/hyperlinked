#include <hyperlib/gameplay/gps.hpp>

namespace hyper
{
    void gps::render(const view::instance& view)
    {
        // 0x0042ADF0 (ev_c8660728...): MOV ECX,[0x00A83E3C]; TEST ECX,ECX;
        // JZ return; PUSH [ESP+4]; CALL 0x0041E5C0 (thiscall, RET 0x4).
        void* const gps_manager = *reinterpret_cast<void**>(0x00A83E3C);
        if (gps_manager != nullptr)
        {
            call_function<void(__thiscall*)(void*, const view::instance&)>(0x0041E5C0)(gps_manager, view);
        }
    }
}
