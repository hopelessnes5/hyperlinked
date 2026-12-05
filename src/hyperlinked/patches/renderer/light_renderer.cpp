#include <hyperlib/renderer/light_renderer.hpp>
#include <hyperlinked/patches/renderer/light_renderer.hpp>

namespace hyper
{
    std::int32_t __cdecl detour_el_setup_lights(light::context::dynamic* context, const light::shaper_rigorous* shaper, const vector3* inst_pos, const matrix4x4* inst_trs, const matrix4x4* camera_trs, const view::base* base)
    {
        if (context == nullptr)
        {
            return -1;
        }

        light_renderer::setup_lights(*context, *shaper, *inst_pos, inst_trs, camera_trs, base);
        return 1;
    }

    std::int32_t __cdecl detour_el_setup_envmap(light::context::dynamic* context, const matrix4x4* inst_trs, const matrix4x4* camera_trs, const vector3* center)
    {
        return light_renderer::setup_envmap(*context, *inst_trs, camera_trs, center) ? 1 : 0;
    }

    void __cdecl detour_el_reset_light_context(light::context::dynamic* context)
    {
        light_renderer::reset_light_context(*context);
    }

    std::int32_t __cdecl detour_el_setup_light_context(light::context::dynamic* context, const light::shaper_rigorous* shaper, const matrix4x4* inst_trs, const matrix4x4* camera_trs, const vector3* center, const view::base* base)
    {
        if (context == nullptr || shaper == nullptr)
        {
            return 0;
        }

        return light_renderer::setup_light_context(*context, *shaper, inst_trs, camera_trs, center, base) ? 1 : 0;
    }

    std::int32_t __cdecl detour_el_clone_light_context(light::context::dynamic* dst, const matrix4x4* inst_trs, const matrix4x4* camera_trs, const vector3* center, const view::base* base, const light::context::dynamic* src)
    {
        // base is accepted for ABI fidelity but is not used by the original or the reconstruction.
        return light_renderer::clone_light_context(*dst, *inst_trs, camera_trs, center, base, *src) ? 1 : 0;
    }

    void __cdecl detour_el_rotate_light_context(light::context::dynamic* dst, const light::context::dynamic* src, const matrix4x4* inst_trs)
    {
        light_renderer::rotate_light_context(*dst, *src, *inst_trs);
    }

    std::uint32_t __cdecl detour_el_query_light_database(light_renderer::query* query, const vector3* position)
    {
        return light_renderer::query_light_database(*query, *position);
    }

    void light_renderer_patches::init()
    {
        // elSetupLights
        hook::jump(0x00746A00, &detour_el_setup_lights);

        // elSetupEnvMap
        hook::jump(0x007397B0, &detour_el_setup_envmap);

        // elResetLightContext
        hook::jump(0x00739920, &detour_el_reset_light_context);

        // elSetupLightContext
        hook::jump(0x007472D0, &detour_el_setup_light_context);

        // elCloneLightContext
        hook::jump(0x00747340, &detour_el_clone_light_context);

        // elRotateLightContext
        hook::jump(0x00746520, &detour_el_rotate_light_context);

        // elQueryLightDatabase
        hook::jump(0x00746230, &detour_el_query_light_database);
    }
}
