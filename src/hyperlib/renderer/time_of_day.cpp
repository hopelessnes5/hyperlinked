#include <hyperlib/renderer/view.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/options.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/renderer/time_of_day.hpp>

namespace hyper
{
    namespace
    {
        struct lighting_params
        {
            time_of_day::params values;
            color some_color;
        };

        ASSERT_SIZE(lighting_params, 0xA0);

        auto& minimum_sun_height = *reinterpret_cast<float*>(0x009F2E88);
        auto& cloud_intensity_override = *reinterpret_cast<float*>(0x00A7AD38);
        auto& frame_delta = *reinterpret_cast<float*>(0x00A99A5C);          // per-frame time delta; exact owner not yet identified
        auto& render_state_flag = *reinterpret_cast<std::uint8_t*>(0x00B74DF9);     // flag at +0x29 of the renderer state object 0x00B74DD0

        float sin_radians(float radians)
        {
            // Native helper 0x0046DCD0 scales radians to the 16-bit game angle, truncates
            // toward zero, and keeps the low 16 bits before evaluating the sine.
            return math::sin(static_cast<std::uint16_t>(static_cast<std::uint32_t>(static_cast<std::int32_t>(radians * 10430.378f))));
        }

        void sample_lighting(lighting_params& out, float blend, const attrib::gen::timeofdaylighting& a, const attrib::gen::timeofdaylighting& b)
        {
            call_function<void(__thiscall*)(lighting_params*, float, const attrib::gen::timeofdaylighting*, const attrib::gen::timeofdaylighting*)>(0x007F0C00)(&out, blend, &a, &b);
        }

        void apply_lighting(lighting_params& out, float blend, const lighting_params& a, const lighting_params& b)
        {
            call_function<void(__thiscall*)(lighting_params*, float, const lighting_params*, const lighting_params*)>(0x007F0EB0)(&out, blend, &a, &b);
        }
    }

    time_of_day::time_of_day() :
        sunny(hashing::vlt_const("sunny")),
        dusk_sunny(hashing::vlt_const("dusk_sunny")),
        overcast(hashing::vlt_const("overcast")),
        dusk_overcast(hashing::vlt_const("dusk_overcast")),
        _0xA01A3942(0xA01A3942u),
        _0x0E1C797C(0x0E1C797Cu),
        _0x94ABDFF0(0x94ABDFF0u),
        _0x919B6689(0x919B6689u),
        update_rate(1.0f),
        current_time_of_day(0.45f),
        sun_azimuth(3.28f),
        latitude(0.5f),
        update_direction(-1)
    {
        this->current.diffuse_color = { 0.61f, 0.49f, 0.23f, 1.0f };
        this->current.ambient_color = { 0.14f, 0.16f, 0.22f, 4.0f };
        this->current.fog_sky_color = { 0.27f, 0.46f, 0.96f, 1.0f };
        this->current.specular_color = { 0.58f, 0.53f, 0.42f, 1.0f };
        this->current.fog_haze_color = { 0.19f, 0.25f, 0.38f, 1.0f };
        this->current.car_spec_scale = 1.0f;
        this->current.env_sky_brightness = 2.5f;
        this->current.fog_sky_color_scale = 2.0f;
        this->current.fog_haze_color_scale = 0.0f;
        this->current.fog_in_light_scatter = 8.0f;
        this->current.fog_sun_falloff = -0.16f;

        this->update_time();
        this->update(0.1f);

        this->some_color = { 0.61f, 0.49f, 0.23f, 1.0f };
    }

    void time_of_day::update_time()
    {
        const float margin = game_flow::manager::instance.current_state == game_flow::state::in_frontend
            ? 0.35f
            : 0.05f;

        if (render_state_flag != 0u)
        {
            this->current_time_of_day = 0.5f;
        }
        else
        {
            this->current_time_of_day += frame_delta * (1.0f / 60.0f) * static_cast<float>(this->update_direction) * this->update_rate * 0.05f;

            if (this->current_time_of_day < margin)
            {
                this->current_time_of_day = margin;
                this->update_direction = -this->update_direction;
            }

            if (this->current_time_of_day > 1.0f - margin)
            {
                this->current_time_of_day = 1.0f - margin;
                this->update_direction = -this->update_direction;
            }
        }

        float time = this->current_time_of_day;

        if (time < margin)
        {
            time = margin;
        }
        else if (time > 1.0f - margin)
        {
            time = 1.0f - margin;
        }

        const float angle = (time - 0.5f) * 3.1415927f;
        const float azimuth = this->sun_azimuth;
        const float latitude = this->latitude;

        const float sin_a = sin_radians(angle);
        const float cos_a = sin_radians(angle + 1.5707964f);
        const float sin_az = sin_radians(azimuth);
        const float cos_az = sin_radians(azimuth + 1.5707964f);
        const float sin_lat = sin_radians(latitude);
        const float cos_lat = sin_radians(latitude + 1.5707964f);

        this->sun_position.x = (sin_a * cos_az + sin_az * sin_lat * cos_a) * 100000.0f;
        this->sun_position.y = (cos_a * sin_lat * cos_az + sin_a * sin_az) * 100000.0f;
        this->sun_position.z = cos_a * cos_lat * 100000.0f;
        this->sun_position.w = 1.0f;

        vector3 direction(this->sun_position.x, this->sun_position.y, this->sun_position.z);
        const float length = direction.magnitude();

        if (length == 0.0f)
        {
            direction = vector3(1.0f, 0.0f, 0.0f);
        }
        else
        {
            direction *= 1.0f / length;
        }

        this->sun_direction.x = direction.x;
        this->sun_direction.y = direction.y;
        this->sun_direction.z = direction.z;
        this->sun_direction.w = 0.0f;
    }

    void time_of_day::update(float intensity)
    {
        float sun_height = this->sun_direction.z;

        if (sun_height < minimum_sun_height)
        {
            sun_height = minimum_sun_height;
        }
        else if (sun_height > 0.5f)
        {
            sun_height = 0.5f;
        }

        this->cloud_intensity = intensity;
        this->cloud_desired = 1.0f - (sun_height - minimum_sun_height) * 4.0f;

        if (cloud_intensity_override >= 0.0f)
        {
            this->cloud_intensity = cloud_intensity_override;
        }

        lighting_params buffer_a;
        lighting_params buffer_b;

        if (options::visual_treatment != 0u)
        {
            sample_lighting(buffer_a, this->cloud_intensity, this->dusk_sunny, this->dusk_overcast);
            sample_lighting(buffer_b, this->cloud_intensity, this->sunny, this->overcast);
        }
        else
        {
            sample_lighting(buffer_a, this->cloud_intensity, this->_0x0E1C797C, this->_0x919B6689);
            sample_lighting(buffer_b, this->cloud_intensity, this->_0xA01A3942, this->_0x94ABDFF0);
        }

        // The native apply writes params + some_color contiguously (0xA0 bytes) starting at &this->current.
        apply_lighting(*reinterpret_cast<lighting_params*>(&this->current), this->cloud_desired, buffer_b, buffer_a);

        this->current.ambient_color.a = 4.0f;
    }

    void time_of_day::init()
    {
        time_of_day::instance = memory::allocate<time_of_day>();
    }
}
