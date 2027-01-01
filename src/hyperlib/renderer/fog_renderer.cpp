#include <cstring>

#include <hyperlib/renderer/fog_renderer.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/streamer/parameter_map.hpp>

namespace hyper
{
    namespace
    {
        // 0x0083F110 (ev_1314693c...): thiscall selector for the alternate fog
        // source. The original keeps the tag in the object at [ECX+0x48]+8 and
        // compares it against ten global tags; an unknown tag yields 0.
        auto alternate_fog_source_index(const void* source) -> std::uint32_t
        {
            const std::uintptr_t base = reinterpret_cast<std::uintptr_t>(source);
            const std::uintptr_t holder = *reinterpret_cast<const std::uint32_t*>(base + 0x48u);
            if (holder == 0u)
            {
                return 0u;
            }

            const auto tag = *reinterpret_cast<const std::uint32_t*>(holder + 0x08u);
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBB094))
            {
                return 1u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBAB88))
            {
                return 2u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBABA0))
            {
                return 3u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBB08C))
            {
                return 4u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBB098))
            {
                return 5u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBB060))
            {
                return 6u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBB078))
            {
                return 7u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBAB9C))
            {
                return 8u;
            }
            if (tag == *reinterpret_cast<const std::uint32_t*>(0x00BBAB84))
            {
                return 9u;
            }
            return tag == *reinterpret_cast<const std::uint32_t*>(0x00BBAB68) ? 10u : 0u;
        }
    }

    fog_renderer::params::params() : enable(1.0f)
    {
    }

    auto fog_renderer::query::calculate_fog(const view::base& view, bool unknown) -> std::uint32_t
    {
        // Evidence (NFSC.exe, Ghidra): FUN_007D1F50 (0x007D1F50)
        // - call shape: __thiscall(query* ECX, view*, bool), returns 1 when fog was written, else 0
        // - callees: 0x007C8130 distance-blend capture on fog accessor (3-arg, includes 50.0 threshold)
        //           0x0083F110 zone/index selector (thiscall; native passes ECX=[0x00BBAA8C])
        //           0x0087EAC0 float-to-int conversion used for packed color bytes
        // Globals below are address-backed because no project name was identified in src/.
        // The native reads 0x00B74D64 only when [0x00A99BBC] != 6, and reads
        // 0x00BBAA8C only in the alternate branch after both gates fail.
        const std::uint32_t fog_state = *reinterpret_cast<const std::uint32_t*>(0x00A99BBC);
        if (fog_state == 6u || *reinterpret_cast<const std::int32_t*>(0x00B74D64) != 0)
        {
            const std::int32_t view_index = static_cast<std::int32_t>(view.id) - 1;
            auto* fog_accessor = reinterpret_cast<parameter_map::accessor_blend_by_distance*>(
                reinterpret_cast<std::uintptr_t>(&parameter_map::accessor::normal_fog_accessor) + static_cast<std::uintptr_t>(view_index) * sizeof(parameter_map::accessor_blend_by_distance));

            if (fog_accessor->layer != nullptr)
            {
                // 0x007C8130: updates blend distance against last position, then captures/blends fog data.
                call_function<void(__thiscall*)(parameter_map::accessor_blend_by_distance*, float, float, float)>(0x007C8130)(
                    fog_accessor,
                    view.camera->current_key.position.x,
                    view.camera->current_key.position.y,
                    50.0f);

                auto read_fog_param = [&](std::uint32_t field_index) -> float
                {
                    // Mirrors inlined accessor field read: requires layer+current_data.
                    // For field indices 2..6 the native null-case writes dword 0
                    // (0x7d2119/0x7d214d/0x7d2181/0x7d21b5/0x7d21e9); for 7..13 it
                    // loads [0x009C248C] (0x7d220d..0x7d22d9).
                    if (fog_accessor->layer == nullptr || fog_accessor->current_data == nullptr)
                    {
                        return field_index < 7u ? 0.0f : *reinterpret_cast<const float*>(0x009C248C);
                    }

                    const std::int32_t field_offset = fog_accessor->layer->field_offsets[field_index];
                    const std::uintptr_t address = reinterpret_cast<std::uintptr_t>(fog_accessor->current_data) + static_cast<std::int32_t>(field_offset);

                    return address != 0u ? *reinterpret_cast<const float*>(address)
                                         : *reinterpret_cast<const float*>(0x009C248C);
                };

                // Field_offsets indices 1..13 are read; index 1 is computed but never
                // dereferenced. The native dead read is guarded by both layer and
                // current_data (0x7d20d3-0x7d20e9).
                if (fog_accessor->layer != nullptr && fog_accessor->current_data != nullptr)
                {
                    (void)(reinterpret_cast<std::uintptr_t>(fog_accessor->current_data) + static_cast<std::int32_t>(fog_accessor->layer->field_offsets[1]));
                }

                const float color_b = read_fog_param(2u);   // field_offsets[2] (+0x08)
                const float color_g = read_fog_param(3u);   // field_offsets[3] (+0x0C)
                const float color_r = read_fog_param(4u);   // field_offsets[4] (+0x10)

                this->falloff = read_fog_param(5u);         // +0x14
                this->falloff_x = read_fog_param(6u);       // +0x18
                this->falloff_y = read_fog_param(7u);       // +0x1C
                this->start = read_fog_param(8u);           // +0x20
                this->end = read_fog_param(9u);             // +0x24
                this->power = read_fog_param(10u);          // +0x28
                this->exponent = read_fog_param(11u);       // +0x2C
                this->sky_falloff = read_fog_param(12u);    // +0x30
                this->sky_offset = read_fog_param(13u);     // +0x34

                // Binary packs color as ((R|0xFFFF8000)<<8 | G)<<8 | B using 0x0087EAC0
                // (math::truncate_to_int32 matches its low 32 bits for float inputs,
                // including NaN/Inf/overflow where the native returns 0).
                // Color source is field_offsets[4]/[3]/[2] (not the query fields that may hold similar values).
                const std::uint32_t r = static_cast<std::uint32_t>(math::truncate_to_int32(color_r)) | 0xFFFF8000u;
                const std::uint32_t g = static_cast<std::uint32_t>(math::truncate_to_int32(color_g));
                const std::uint32_t b = static_cast<std::uint32_t>(math::truncate_to_int32(color_b));
                const std::uint32_t packed_color = ((r << 8) | g) << 8 | b;
                std::memcpy(&this->color, &packed_color, sizeof(packed_color));

                if (*reinterpret_cast<const std::int32_t*>(0x00B74D64) != 0)
                {
                    // Override globals (addresses observed; names unknown).
                    this->falloff = *reinterpret_cast<float*>(0x00A72C58);
                    this->falloff_x = *reinterpret_cast<float*>(0x00A72C5C);
                    this->falloff_y = *reinterpret_cast<float*>(0x00A72C60);
                    this->start = *reinterpret_cast<float*>(0x00B69C48);
                    this->end = *reinterpret_cast<float*>(0x00A72C6C);
                    this->power = *reinterpret_cast<float*>(0x00A72C70);
                    this->exponent = *reinterpret_cast<float*>(0x00A72C74);
                    this->sky_falloff = *reinterpret_cast<float*>(0x00A72C84);
                    this->sky_offset = *reinterpret_cast<float*>(0x00A72C88);

                    const std::uint32_t orv = static_cast<std::uint32_t>(*reinterpret_cast<std::int32_t*>(0x00A72C80));
                    const std::uint32_t ogv = static_cast<std::uint32_t>(*reinterpret_cast<std::int32_t*>(0x00A72C7C));
                    const std::uint32_t obv = static_cast<std::uint32_t>(*reinterpret_cast<std::int32_t*>(0x00A72C78));
                    const std::uint32_t packed_override = ((((orv << 8) | ogv) << 8) | obv) & 0x00FFFFFFu | 0x80000000u;
                    std::memcpy(&this->color, &packed_override, sizeof(packed_override));
                }

                return 1u;
            }
        }
        else
        {
            void* const fog_alt_source = *reinterpret_cast<void**>(0x00BBAA8C);
            if (fog_alt_source == nullptr)
            {
                (void)unknown;
                return 0u;
            }

            // Alternate path: zone-indexed global tables (names/ownership unknown).
            // Native: MOV ECX,[0x00BBAA8C]; CALL 0x0083F110; result used as dword index (ESI).
            const std::uint32_t index = alternate_fog_source_index(fog_alt_source);

            // Native converts color B/G/R first via 0x0087EAC0, adds 2^32 in x87 for
            // negative results and keeps the three extended values on the FPU stack
            // until the final packing; their low 32 bits equal uint32(truncate).
            const std::uint32_t b = static_cast<std::uint32_t>(math::truncate_to_int32((*reinterpret_cast<float(*)[11]>(0x00A798E4))[index]));
            const std::uint32_t g = static_cast<std::uint32_t>(math::truncate_to_int32((*reinterpret_cast<float(*)[11]>(0x00A79910))[index]));
            const std::uint32_t r = static_cast<std::uint32_t>(math::truncate_to_int32((*reinterpret_cast<float(*)[11]>(0x00A7993C))[index])) | 0xFFFF8000u;

            // Native loads falloff_x (+0x7d1fe1) before falloff (+0x7d1fe8).
            const float alt_falloff_x = (*reinterpret_cast<float(*)[11]>(0x00A79A70))[index];
            const float alt_falloff = (*reinterpret_cast<float(*)[11]>(0x00A799C0))[index];
            this->falloff = alt_falloff;
            this->falloff_x = alt_falloff_x;
            this->falloff_y = (*reinterpret_cast<float(*)[11]>(0x00A79A9C))[index];
            this->start = (*reinterpret_cast<float(*)[11]>(0x00B74D68))[index];
            this->end = (*reinterpret_cast<float(*)[11]>(0x00A79968))[index];
            this->power = (*reinterpret_cast<float(*)[11]>(0x00A79A18))[index];
            this->exponent = (*reinterpret_cast<float(*)[11]>(0x00A79994))[index];
            this->sky_falloff = (*reinterpret_cast<float(*)[11]>(0x00A79AF4))[index];
            this->sky_offset = (*reinterpret_cast<float(*)[11]>(0x00A799EC))[index];

            const std::uint32_t packed_color = ((r << 8) | g) << 8 | b;
            std::memcpy(&this->color, &packed_color, sizeof(packed_color));

            (void)unknown;
            return 1u;
        }

        (void)unknown;
        return 0u;
    }

    // 0x0070F950 (ev_d7b88a10..., SEH frame): ptr = 0x006A1560(0x2C) (CRT malloc);
    // if ptr != 0, 0x0073E880(ptr) writes 1.0f at [ptr+0x28]; [0x00B4295C] = ptr
    // (including null on allocation failure). Native uses the CRT heap, not the
    // game memory pool used by memory::allocate.
    void fog_renderer::initialize()
    {
        void* const ptr = call_function<void*(__cdecl*)(std::uint32_t)>(0x006A1560)(0x2Cu);
        if (ptr != nullptr)
        {
            *reinterpret_cast<float*>(reinterpret_cast<std::uintptr_t>(ptr) + 0x28u) = 1.0f;
        }

        fog_renderer::params::instance = reinterpret_cast<fog_renderer::params*>(ptr);
    }

    void fog_renderer::assign_parameters(params* parameters, const view::base& view)
    {
        fog_renderer::query::instance.calculate_fog(view, false);

        parameters->start = fog_renderer::query::instance.start;
        parameters->end = fog_renderer::query::instance.end;
        parameters->power = fog_renderer::query::instance.power;
        parameters->exponent = fog_renderer::query::instance.exponent;
        parameters->sky_falloff = fog_renderer::query::instance.sky_falloff;
        parameters->sky_offset = fog_renderer::query::instance.sky_offset;
        parameters->color.r = fog_renderer::query::instance.color.r * 0.0039215689f;
        parameters->color.g = fog_renderer::query::instance.color.g * 0.0039215689f;
        parameters->color.b = fog_renderer::query::instance.color.b * 0.0039215689f;
        parameters->color.a = 1.0f;
    }

    // 0x0073E9A0 (ev_d726b12c..., ECX=params, arg0=effect, RET 0x4): there is no
    // null check on params; 1/(end-start) is computed before the [effect+0xBD8]
    // guard; once that guard passes the three float/vector setters are unchecked;
    // FogColor is set unconditionally with 0x0087EAC0 truncation of r/g/b*255.
    void fog_renderer::apply_parameters(const params* parameters, effect* effect)
    {
        const float fog_value_y = 1.0f / (parameters->end - parameters->start);

        if (effect->has_parameter(effect::parameter_type::cvFogValue))
        {
            vector4 value =
            {
                parameters->end,
                fog_value_y,
                parameters->power,
                parameters->exponent
            };

            effect->set_float_unchecked(effect::parameter_type::cfFogEnable, parameters->enable);

            effect->set_vector_unchecked(effect::parameter_type::cvFogValue, value);

            effect->set_vector_unchecked(effect::parameter_type::cvFogColour, parameters->color.as_vector4());
        }

        const std::uint32_t r = static_cast<std::uint32_t>(math::truncate_to_int32(parameters->color.r * 255.0f));
        const std::uint32_t g = static_cast<std::uint32_t>(math::truncate_to_int32(parameters->color.g * 255.0f));
        const std::uint32_t b = static_cast<std::uint32_t>(math::truncate_to_int32(parameters->color.b * 255.0f));
        const std::uint32_t packed_color = ((r | 0xFFFFFF00u) << 8 | (g & 0xFFu)) << 8 | (b & 0xFFu);
        effect->set_int_unchecked(effect::parameter_type::FogColor, static_cast<std::int32_t>(packed_color));
    }
}
