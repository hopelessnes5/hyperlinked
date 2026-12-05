#include <hyperlib/renderer/gamma.hpp>

namespace hyper
{
    void gamma::set_brightness()
    {
        call_function<void(__thiscall*)(gamma*)>(0x0073BC80)(this);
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
