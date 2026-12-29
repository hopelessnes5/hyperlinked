#include <thread>
#include <hyperlib/global_vars.hpp>
#include <hyperlib/utils/utils.hpp>
#include <hyperlib/gameplay/game_flow.hpp>

using signed_t = std::make_signed_t<size_t>;

namespace hyper
{
    void utils::init_ticker()
    {
        // 0x0046CE30 takes a float period; every native caller pushes 0x476A6000 (60000.0f).
        call_function<void(__cdecl*)(float)>(0x0046CE30)(60000.0f);
    }

    auto utils::get_ticker() -> std::uint32_t
    {
        // 0x0046CEC0 (ev_77d75c30...): QueryPerformanceCounter followed by
        // __allshr (0x0087EDF0) with the shift stored at 0x00A8534C.
        LARGE_INTEGER counter;
        ::QueryPerformanceCounter(&counter);
        // __allshr branches only on CL, so the high 24 bits of the dword are ignored.
        const std::uint8_t shift = static_cast<std::uint8_t>(*reinterpret_cast<const std::uint32_t*>(0x00A8534C));
        const std::int64_t value = counter.QuadPart;
        const std::int64_t shifted = shift >= 64u ? (value >> 63) : (value >> shift);
        return static_cast<std::uint32_t>(shifted);
    }

    auto utils::get_ticker_difference(std::uint32_t start_ticks) -> float
    {
        return call_function<float(__cdecl*)(std::uint32_t)>(0x00473170)(start_ticks);
    }

    auto utils::get_ticker_difference(std::uint32_t start_ticks, std::uint32_t end_ticks) -> float
    {
        return call_function<float(__cdecl*)(std::uint32_t, std::uint32_t)>(0x0046CEF0)(start_ticks, end_ticks);
    }

    auto utils::get_real_time() -> float
    {
        return static_cast<float>(global::real_time_packed) * 0.00025f;
    }

    auto utils::get_world_time() -> float
    {
        return static_cast<float>(global::world_time_packed) * 0.00025f;
    }

    auto utils::get_render_time() -> float
    {
        if (game_flow::manager::instance.current_state == game_flow::state::in_frontend)
        {
            return utils::get_real_time();
        }
        else
        {
            return utils::get_world_time();
        }
    }

    auto utils::zero_buffer(std::uint32_t) -> void*
    {
        // 0x00678410 (ev_4730985b..., 0x678410..0x678415): MOV EAX,0x00A989D8; RET.
        // The requested size argument is ignored by the original.
        return reinterpret_cast<void*>(0x00A989D8);
    }

    void utils::thread_yield(std::uint32_t ms)
    {
        // 0x0046D0E0 is a JMP thunk to 0x0088C933 (ev_d236e8de...), which calls
        // SleepEx with bAlertable = TRUE through the import at 0x009C1140.
        ::SleepEx(ms, TRUE);
    }

    auto utils::scan_hash_table_key16(std::uint16_t key, const void* table_ptr, size_t table_size, size_t key_offset, size_t entry_size) -> void*
    {
        if (table_ptr == nullptr || table_size == 0u || (key_offset + sizeof(std::uint32_t) > entry_size))
        {
            return nullptr;
        }

        signed_t start = 0;
        signed_t end = static_cast<signed_t>(table_size) - 1;

        while (start <= end)
        {
            size_t middle = static_cast<size_t>(start + ((end - start) >> 1u)); // do this instead of (end + start) >> 1 b/c no overflow

            uintptr_t address = reinterpret_cast<uintptr_t>(table_ptr) + middle * entry_size;

            std::uint16_t compare = *reinterpret_cast<std::uint16_t*>(address + key_offset);

            if (key == compare)
            {
                while (address > reinterpret_cast<uintptr_t>(table_ptr))
                {
                    uintptr_t previous = address - entry_size;

                    std::uint16_t another = *reinterpret_cast<std::uint16_t*>(previous + key_offset);

                    if (key != another)
                    {
                        break;
                    }

                    address = previous;
                }

                return reinterpret_cast<void*>(address);
            }

            if (key < compare)
            {
                end = static_cast<signed_t>(middle) - 1;
            }
            else
            {
                start = static_cast<signed_t>(middle) + 1;
            }
        }

        return nullptr;
    }

    auto utils::scan_hash_table_key32(std::uint32_t key, const void* table_ptr, size_t table_size, size_t key_offset, size_t entry_size) -> void*
    {
        if (table_ptr == nullptr || table_size == 0u || (key_offset + sizeof(std::uint32_t) > entry_size))
        {
            return nullptr;
        }

        signed_t start = 0;
        signed_t end = table_size - 1;

        while (start <= end)
        {
            size_t middle = static_cast<size_t>(start + ((end - start) >> 1u)); // do this instead of (end + start) >> 1 b/c no overflow

            uintptr_t address = reinterpret_cast<uintptr_t>(table_ptr) + middle * entry_size;

            std::uint32_t compare = *reinterpret_cast<std::uint32_t*>(address + key_offset);

            if (key == compare)
            {
                while (address > reinterpret_cast<uintptr_t>(table_ptr))
                {
                    uintptr_t previous = address - entry_size;

                    std::uint32_t another = *reinterpret_cast<std::uint32_t*>(previous + key_offset);

                    if (key != another)
                    {
                        break;
                    }

                    address = previous;
                }

                return reinterpret_cast<void*>(address);
            }

            if (key < compare)
            {
                end = static_cast<signed_t>(middle) - 1;
            }
            else
            {
                start = static_cast<signed_t>(middle) + 1;
            }
        }

        return nullptr;
    }
}
