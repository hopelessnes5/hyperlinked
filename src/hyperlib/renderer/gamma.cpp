#include <cmath>

#include <hyperlib/renderer/gamma.hpp>
#include <hyperlib/renderer/directx.hpp>

namespace hyper
{
    void gamma::build_ramp(float gamma_value)
    {
        for (std::uint32_t i = 0u; i < 0x100u; ++i)
        {
            const float x = static_cast<float>(i) * (1.0f / 255.0f);
            const float v = ::pow(x, gamma_value) * 65535.0f + 0.5f;
            const std::uint16_t entry = static_cast<std::uint16_t>(static_cast<std::uint32_t>(v));

            this->ramp.red[i] = entry;
            this->ramp.green[i] = entry;
            this->ramp.blue[i] = entry;
        }
    }

    void gamma::set_brightness()
    {
        if (this->change_level_enabled)
        {
            this->build_ramp(gamma::sf_gamma);

            if (directx::device() != nullptr)
            {
                directx::device()->SetGammaRamp(0u, 0u, &this->ramp);
            }

            this->change_level_enabled = false;
        }
    }

    void gamma::set_brightness_level(float brightness)
    {
        float level = 0.0f;
        if (brightness > 0.0f)
        {
            level = brightness;
            if (brightness > 1.0f)
            {
                level = 1.0f;
            }
        }

        gamma::sf_gamma = (1.0f - level) + 0.5f;
        this->change_level_enabled = true;
    }
}
