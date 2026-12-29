#include <hyperlib/renderer/view.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/options.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/renderer/time_of_day.hpp>
#include <hyperlib/utils/utils.hpp>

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

        // 0x00710B10: no arguments, reads the whole DWORD options::visual_treatment (0x00A65394) and
        // returns AL = (value != 0). Evidence: ev_ae409199ca1f36ebaee8f6b94549076bd3a4b3868357e18034eb18a58b86a09c.
        bool visual_treatment_enabled()
        {
            return options::visual_treatment != 0u;
        }

        // 0x007AA370: __thiscall getter, returns AL = byte [ECX + 0x29], no side effects.
        // 0x007F1080 passes 0x00B74DD0 (the object holding OnlineRacer slots), so +0x29 is 0x00B74DF9.
        // Only the effect on time is known. Evidence: ev_887b1fdda7921563fe6e9648197185e63cda2a80a0d8eb879b1064088c3f8100.
        std::uint8_t fixed_time_flag(const void* owner)
        {
            return *reinterpret_cast<const std::uint8_t*>(static_cast<const std::uint8_t*>(owner) + 0x29);
        }

        constexpr std::uintptr_t online_racer_slots = 0x00B74DD0;

        float sin_radians(float radians)
        {
            // Native helper 0x0046DCD0 scales radians to the 16-bit game angle, truncates
            // toward zero, and keeps the low 16 bits before evaluating the sine.
            return math::sin(static_cast<std::uint16_t>(static_cast<std::uint32_t>(static_cast<std::int32_t>(radians * 10430.378f))));
        }

        using lighting_profile = attrib::gen::timeofdaylighting;

        template <typename T>
        const T* lighting_attribute(const lighting_profile& profile, std::uint32_t key)
        {
            if (const T* value = profile.attribute<T>(key))
            {
                return value;
            }

            return static_cast<const T*>(utils::zero_buffer(sizeof(T)));
        }

        // 0x007F0C00 reads the second profile first for attributes outside the fixed layout.
        void sample_lighting(lighting_params& out, float blend, const lighting_profile& from, const lighting_profile& to)
        {
            const auto rgb = [blend](color& result, const vector4& a, const vector4& b)
            {
                result.r = math::lerp(a.x, b.x, blend);
                result.g = math::lerp(a.y, b.y, blend);
                result.b = math::lerp(a.z, b.z, blend);
            };

            const auto scalar = [&](std::uint32_t key)
            {
                const float* b = lighting_attribute<float>(to, key);
                const float* a = lighting_attribute<float>(from, key);
                return math::lerp(*a, *b, blend);
            };

            const auto a = [&from] { return from.as<lighting_profile>(); };
            const auto b = [&to] { return to.as<lighting_profile>(); };
            auto& values = out.values;
            rgb(values.diffuse_color, a()->diffuse_color, b()->diffuse_color);
            rgb(values.ambient_color, a()->ambient_color, b()->ambient_color);
            rgb(values.specular_color, a()->specular_color, b()->specular_color);
            values.car_spec_scale = math::lerp(a()->car_spec_scale, b()->car_spec_scale, blend);
            values.env_sky_brightness = math::lerp(a()->env_sky_brightness, b()->env_sky_brightness, blend);

            const vector4* sky_to = lighting_attribute<vector4>(to, 0x1D76EA96u);
            const vector4* sky_from = lighting_attribute<vector4>(from, 0x1D76EA96u);
            rgb(values.fog_sky_color, *sky_from, *sky_to);
            rgb(values.fog_haze_color, a()->fog_haze_color, b()->fog_haze_color);
            values.fog_sky_color_scale = math::lerp(a()->fog_sky_color_scale, b()->fog_sky_color_scale, blend);
            values.fog_haze_color_scale = math::lerp(a()->fog_haze_color_scale, b()->fog_haze_color_scale, blend);
            values.fog_in_light_scatter = scalar(0x00756239u);
            values.fog_sun_falloff = scalar(0x2EF8A8BFu);
            values.fog_distance_scale = math::lerp(a()->fog_distance_scale, b()->fog_distance_scale, blend);
            rgb(out.some_color, a()->some_color, b()->some_color);
        }

        // 0x007F0EB0 never consumes sample alpha, car_shadow_color or padding.
        void apply_lighting(time_of_day& out, float blend, const lighting_params& from, const lighting_params& to)
        {
            const auto rgb = [blend](color& result, const color& a, const color& b)
            {
                result.r = math::lerp(a.r, b.r, blend);
                result.g = math::lerp(a.g, b.g, blend);
                result.b = math::lerp(a.b, b.b, blend);
            };

            const auto& a = from.values;
            const auto& b = to.values;
            auto& values = out.current;
            rgb(values.diffuse_color, a.diffuse_color, b.diffuse_color);
            rgb(values.ambient_color, a.ambient_color, b.ambient_color);
            rgb(values.specular_color, a.specular_color, b.specular_color);
            values.car_spec_scale = math::lerp(a.car_spec_scale, b.car_spec_scale, blend);
            values.env_sky_brightness = math::lerp(a.env_sky_brightness, b.env_sky_brightness, blend);
            rgb(values.fog_sky_color, a.fog_sky_color, b.fog_sky_color);
            rgb(values.fog_haze_color, a.fog_haze_color, b.fog_haze_color);
            values.fog_sky_color_scale = math::lerp(a.fog_sky_color_scale, b.fog_sky_color_scale, blend);
            values.fog_haze_color_scale = math::lerp(a.fog_haze_color_scale, b.fog_haze_color_scale, blend);
            values.fog_in_light_scatter = math::lerp(a.fog_in_light_scatter, b.fog_in_light_scatter, blend);
            values.fog_sun_falloff = math::lerp(a.fog_sun_falloff, b.fog_sun_falloff, blend);
            values.fog_distance_scale = math::lerp(a.fog_distance_scale, b.fog_distance_scale, blend);
            rgb(out.some_color, from.some_color, to.some_color);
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

        if (fixed_time_flag(reinterpret_cast<const void*>(online_racer_slots)) != 0u)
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

        // An unordered time uses the lower bound for the angle only.
        if (!(time > margin))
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

        const vector3 direction = math::normalize_direction(this->sun_position.as_vector3());

        this->sun_direction.x = direction.x;
        this->sun_direction.y = direction.y;
        this->sun_direction.z = direction.z;
        this->sun_direction.w = 0.0f;
    }

    void time_of_day::update(float intensity)
    {
        float sun_height = this->sun_direction.z;

        // Unordered heights select the same blend as the minimum height.
        if (!(sun_height > minimum_sun_height))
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

        if (visual_treatment_enabled())
        {
            sample_lighting(buffer_a, this->cloud_intensity, this->dusk_sunny, this->dusk_overcast);
            sample_lighting(buffer_b, this->cloud_intensity, this->sunny, this->overcast);
        }
        else
        {
            sample_lighting(buffer_a, this->cloud_intensity, this->_0x0E1C797C, this->_0x919B6689);
            sample_lighting(buffer_b, this->cloud_intensity, this->_0xA01A3942, this->_0x94ABDFF0);
        }

        apply_lighting(*this, this->cloud_desired, buffer_b, buffer_a);

        this->current.ambient_color.a = 4.0f;
    }

    void time_of_day::init()
    {
        time_of_day::instance = memory::allocate<time_of_day>();
    }
}
