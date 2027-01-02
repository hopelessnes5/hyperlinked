#include <hyperlib/assets/scenery.hpp>
#include <hyperlib/renderer/model_renderer.hpp>

namespace hyper
{
    void model_renderer::render(const view::instance& view, instance_flags flags)
    {
        // 0x007D1C40 (ev_fae7d7f4..., 0x7D1C40..0x7D1C56): MOV EAX,[ESP+8];
        // MOV ECX,[ESP+4]; PUSH 1; PUSH 1; PUSH EAX; PUSH ECX;
        // CALL 0x007C45C0; ADD ESP,0x10; RET. External callee remains native.
        call_function<void(__cdecl*)(const view::instance&, instance_flags, std::uint32_t, std::uint32_t)>(0x007C45C0)(
            view, flags, 1u, 1u);
    }
}
