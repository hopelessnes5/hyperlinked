#pragma once

#include <cstdint>
#include <hyperlib/math.hpp>

namespace hyper
{
    class trolli final
    {
    public:
        volatile std::uint32_t use_matrix;
        volatile std::uint32_t Pad1;
        volatile std::uint32_t Pad2;
        volatile std::uint32_t Pad3;
        matrix4x4 camera_matrix;

    public:
        static inline std::uint32_t& disable_communication = *reinterpret_cast<std::uint32_t*>(0x00A9E6BC);

        // The camera setter updates this word when choosing its matrix source; other uses are unknown.
        static inline std::uint32_t& camera_matrix_state = *reinterpret_cast<std::uint32_t*>(0x00A8ABB4);

        static inline trolli& instance = *reinterpret_cast<trolli*>(0x00A8AB10);
    };
}
