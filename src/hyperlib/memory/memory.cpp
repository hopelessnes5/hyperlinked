#include <algorithm>
#include <hyperlib/math.hpp>
#include <hyperlib/bench.hpp>
#include <hyperlib/memory/memory.hpp>
#include <hyperlib/memory/slot_pool.hpp>
#include <hyperlib/memory/ts_memory_pool.hpp>

namespace hyper
{
    bool memory::memory_tracing_ = false;

    bool memory::verify_free_patterns_ = false;

#if defined(USE_HYPER_MEMORY)
    memory_pool memory::pools_[static_cast<std::uint32_t>(memory::pool_type::count)]{};

    memory::memory_pool_info memory::pool_infos_[static_cast<std::uint32_t>(memory::pool_type::count)]{};

    bool memory::initialized_ = false;

    bool memory::free_unused_buffers_ = true;

    std::int32_t memory::verification_interval_ = 0;

    size_t memory::total_allocations_ = 0u;

    slot_pool_manager memory::slot_manager_{};
#endif

    void memory::initialize()
    {
        if (!memory::initialized_)
        {
#if defined(USE_HYPER_MEMORY)
            memory::initialize_pool(pool_type::main, nullptr, 0u, "Main Pool");
            memory::pools_[static_cast<std::uint32_t>(pool_type::main)].set_limitness(true);
#else
            memory::initialize_pool(pool_type::main, nullptr, 0u, reinterpret_cast<const char*>(0x009C6E30));
#endif
            memory::initialized_ = true;
        }
    }

    void memory::close()
    {
        if (memory::initialized_)
        {
            memory::close_pool(pool_type::main);

            memory::initialized_ = false;
        }
    }

    void memory::initialize_pool(memory::pool_type type, void* address, alloc_size_t size, const char* debug_name)
    {
        memory::pool_infos_[static_cast<std::uint32_t>(type)].top_means_larger_address = false;
        memory::pool_infos_[static_cast<std::uint32_t>(type)].overflow_pool_number = -1;
        memory::pool_infos_[static_cast<std::uint32_t>(type)].default_alignment = 0x10u;
        auto& pool = memory::pools_[static_cast<std::uint32_t>(type)];
#if !defined(USE_HYPER_MEMORY)
        // 0x0047699F publishes the pool before its initializer runs.
        memory::pool_ptr_[static_cast<std::uint32_t>(type)] = &pool;
#endif
        pool.initialize(address, size, static_cast<char>(type), debug_name);
    }

    void memory::close_pool(memory::pool_type type)
    {
#if defined(USE_HYPER_MEMORY)
        memory::pools_[static_cast<std::uint32_t>(type)].close();
#else
        auto& pool = memory::pool_ptr_[static_cast<std::uint32_t>(type)];
        pool->close();
        pool = nullptr;
#endif
    }

    auto memory::create_persistent_pool(alloc_size_t size) -> pool_type
    {
        std::int32_t persistent = memory::get_free_memory_pool_number();

        ASSERT(persistent >= 0);

#if defined(_DEBUG)
        void* buffer = memory::malloc_debug(size, 0u, __FILE__, __LINE__);
#else
        void* buffer = memory::malloc(size, 0u);
#endif
        memory::initialize_pool(static_cast<pool_type>(persistent), buffer, size, "Persistent Pool");

        return static_cast<pool_type>(persistent);
    }

    auto memory::get_allocation_count() -> size_t
    {
        return memory::total_allocations_;
    }

    auto memory::registered_pool(memory::pool_type type) -> memory_pool*
    {
#if defined(USE_HYPER_MEMORY)
        auto& pool = memory::pools_[static_cast<std::uint32_t>(type)];
        return pool.initialized() ? &pool : nullptr;
#else
        return memory::pool_ptr_[static_cast<std::uint32_t>(type)];
#endif
    }

    bool memory::is_memory_pool_initialized(memory::pool_type type)
    {
        return memory::registered_pool(type) != nullptr;
    }

    bool memory::is_memory_pool_unlimited(memory::pool_type type)
    {
        if (memory::is_memory_pool_initialized(type))
        {
            return memory::pools_[static_cast<std::uint32_t>(type)].is_unlimited();
        }

        const memory_pool::override_info* override_info = memory::pool_infos_[static_cast<std::uint32_t>(type)].override_info;

        if (override_info != nullptr)
        {
            return override_info->get_amount_free() == static_cast<alloc_size_t>(std::numeric_limits<std::int32_t>::max());
        }

        return false;
    }

    void memory::set_pool_override_info(memory::pool_type type, const memory_pool::override_info* override_info)
    {
        memory_pool_info& pool_info = memory::pool_infos_[static_cast<std::uint32_t>(type)];

        pool_info.override_info = override_info;
        pool_info.overflow_pool_number = -1;
    }

    void memory::reserve_memory_pool(memory::pool_type type)
    {
        memory::pool_infos_[static_cast<std::uint32_t>(type)].number_reserved = true;
    }

    void memory::set_memory_pool_debug_fill(memory::pool_type type, bool fill)
    {
        if (memory::is_memory_pool_initialized(type))
        {
            memory::pools_[static_cast<std::uint32_t>(type)].set_debug_fill(fill);
        }
    }

    void memory::set_memory_pool_debug_tracing(memory::pool_type type, bool trace)
    {
#if !defined(USE_HYPER_MEMORY)
        if (memory::is_memory_pool_initialized(type))
        {
            memory::pools_[static_cast<std::uint32_t>(type)].set_debug_tracing(trace);
        }
#endif
    }

    void memory::set_memory_pool_limitness(memory::pool_type type, bool unlimited)
    {
        if (memory::is_memory_pool_initialized(type))
        {
            memory::pools_[static_cast<std::uint32_t>(type)].set_limitness(unlimited);
        }
    }

    void memory::set_memory_pool_top_direction(memory::pool_type type, bool top_means_larger_address)
    {
        memory::pool_infos_[static_cast<std::uint32_t>(type)].top_means_larger_address = top_means_larger_address;
    }

    void memory::set_memory_pool_default_alignment(memory::pool_type type, std::uint32_t alignment)
    {
        memory::pool_infos_[static_cast<std::uint32_t>(type)].default_alignment = alignment;
    }

    void memory::set_memory_pool_overflow_number(memory::pool_type type, std::int32_t number)
    {
        memory::pool_infos_[static_cast<std::uint32_t>(type)].overflow_pool_number = number;
    }

    void memory::verify_pool_integrity(memory::pool_type type)
    {
        BENCHMARK();

        if (memory::is_memory_pool_initialized(type))
        {
            memory::registered_pool(type)->verify_pool_integrity(true);
        }
    }

    bool memory::is_in_memory_pool(memory::pool_type type, const void* ptr)
    {
        const auto* external = memory::pool_infos_[static_cast<std::uint32_t>(type)].override_info;
        if (external && external->contains(ptr))
        {
            return true;
        }

        const auto* pool = memory::registered_pool(type);
        return pool && pool->is_inside_initial_zone(ptr);
    }

    auto memory::get_malloc_size(const void* ptr) -> alloc_size_t
    {
        return ptr == nullptr ? 0u : memory_pool::allocation_size(ptr);
    }
    
    auto memory::get_pool_allocations(memory::pool_type type, void** allocations, std::uint32_t max_allocations) -> std::uint32_t
    {
        BENCHMARK();

        if (memory::is_memory_pool_initialized(type))
        {
            return memory::pools_[static_cast<std::uint32_t>(type)].get_allocations(allocations, max_allocations);
        }

        return 0u;
    }

    void memory::print_pool_allocations(memory::pool_type type)
    {
        BENCHMARK();

        if (memory::is_memory_pool_initialized(type))
        {
            memory::pools_[static_cast<std::uint32_t>(type)].print_allocations();
        }
    }

    auto memory::get_free_memory_pool_number() -> std::int32_t
    {
        for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(pool_type::count); ++i)
        {
            memory_pool_info& pool_info = memory::pool_infos_[i];

            if (!pool_info.number_reserved && pool_info.override_info == nullptr && !memory::is_memory_pool_initialized(static_cast<pool_type>(i)))
            {
                return i;
            }
        }

        return -1;
    }

    auto memory::get_memory_pool_name(memory::pool_type type) -> const char*
    {
        if (const auto* pool = memory::registered_pool(type))
        {
            return pool->debug_name();
        }

        const memory_pool::override_info* override_info = memory::pool_infos_[static_cast<std::uint32_t>(type)].override_info;

        if (override_info != nullptr)
        {
            return override_info->name();
        }

        return nullptr;
    }

    auto memory::get_memory_pool_index(const char* name) -> std::int32_t
    {
        // 0x00471330 folds ASCII only. Two null names compare equal.
        const auto matches = [name](const char* candidate)
        {
            if (!candidate || !name)
            {
                return candidate == name;
            }

            const auto upper = [](char c) { return c >= 'a' && c <= 'z' ? c - 'a' + 'A' : c; };
            const char* query = name;
            while (*candidate && upper(*candidate) == upper(*query))
            {
                ++candidate;
                ++query;
            }

            return *candidate == *query;
        };

        for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(pool_type::count); ++i)
        {
            const auto* pool = memory::registered_pool(static_cast<pool_type>(i));
            if (pool && matches(pool->debug_name()))
            {
                return i;
            }

            const auto* external = memory::pool_infos_[i].override_info;
            if (external && matches(external->name()))
            {
                return i;
            }
        }

        return -1;
    }

    auto memory::largest_malloc(std::uint32_t params) -> alloc_size_t
    {
        BENCHMARK();

        const auto type = memory::get_pool_number(params);
        const auto index = static_cast<std::uint32_t>(type);
        auto* pool = memory::registered_pool(type);
        if (!pool)
        {
            const auto* external = memory::pool_infos_[index].override_info;
            return external ? external->get_largest_free_block() : 0u;
        }

        // 0x00475120: only the registered main pool reports a fixed limit.
        if (type == pool_type::main)
        {
            return 0x06300000u;
        }

        const auto largest = pool->get_largest_free_block();
        auto alignment = memory::get_alignment(params);
        if (alignment == 0u)
        {
            alignment = memory::pool_infos_[index].default_alignment;
        }

        if (static_cast<std::int32_t>(alignment) < 0x80)
        {
            alignment = 0x80u;
        }

        // The fixed allowance is independent of the header size and offset.
        const std::uint32_t available = largest - 0x5Cu - alignment;
        return static_cast<std::int32_t>(available) < 0 ? 0u : available;
    }

    auto memory::count_free_memory(memory::pool_type type) -> alloc_size_t
    {
        BENCHMARK();

        if (auto* pool = memory::registered_pool(type))
        {
            return pool->get_amount_free();
        }

        const auto* external = memory::pool_infos_[static_cast<std::uint32_t>(type)].override_info;
        return external ? external->get_amount_free() : 0u;
    }

    auto __cdecl memory::ware_malloc(alloc_size_t size, const char* debug_text, std::uint32_t debug_line, std::uint32_t params) -> void*
    {
        BENCHMARK();

        pool_type pool_number = memory::get_pool_number(params);

        memory_pool_info* pool_info = &memory::pool_infos_[static_cast<std::uint32_t>(pool_number)];

        std::int32_t overflow_pool_number = pool_info->overflow_pool_number;

        if (overflow_pool_number != -1)
        {
            std::uint32_t overflow_params = memory::overwrite_pool(params, overflow_pool_number);

            if (static_cast<std::int32_t>(memory::largest_malloc(overflow_params)) > static_cast<std::int32_t>(size))
            {
                pool_number = static_cast<pool_type>(pool_info->overflow_pool_number);

                pool_info = &memory::pool_infos_[static_cast<std::uint32_t>(pool_number)];

                params = overflow_params;
            }
        }

        if (pool_info->top_means_larger_address)
        {
            params = memory::toggle_top_start(params);
        }

        const memory_pool::override_info* override_info = pool_info->override_info;

        if (override_info != nullptr)
        {
            return override_info->allocate_memory(size, debug_text, static_cast<std::int32_t>(debug_line), params);
        }

#if !defined(USE_HYPER_MEMORY)
        // 0x00476BA2: only the ordinary pool path publishes the last request.
        *reinterpret_cast<const char**>(0x00A85394) = debug_text;
        *reinterpret_cast<std::uint32_t*>(0x00A85398) = debug_line;
#endif

        if (!memory::initialized_)
        {
            memory::initialize();
        }

        pool_number = memory::get_pool_number(params);
        if (memory::auto_verify_pool_integrity())
        {
            if (auto* registered = memory::registered_pool(pool_number))
            {
                registered->verify_pool_integrity(true);
            }
        }

        std::uint32_t alignment = memory::get_alignment(params);

        if (alignment == 0u)
        {
            alignment = pool_info->default_alignment;
        }

        ASSERT(math::is_pow_2(alignment));

        ASSERT(memory::is_memory_pool_initialized(pool_number));

        memory_pool& pool = *memory::registered_pool(pool_number);
        
        std::uint32_t offset = memory::get_offset(params);

        void* ptr = pool.allocate_memory(static_cast<char>(pool_number), size, alignment, offset, memory::get_start_from_top(params), memory::get_use_best_fit(params), debug_text, static_cast<std::int32_t>(debug_line));

        if (ptr == nullptr)
        {
            pool.print_allocations();

            alloc_size_t amount_free = pool.get_amount_free();

            alloc_size_t largest = memory::largest_malloc(params);

            const char* name = pool.pool_name();

            HYPER_FAIL("ERROR:  Out of memory in pool %s allocating %s (size = %d).  Largest possible = %d  Total = %d", name, debug_text, size, largest, amount_free);
        }

        return ptr;
    }

    auto __cdecl memory::malloc(alloc_size_t size, std::uint32_t params) -> void*
    {
        return memory::ware_malloc(size, nullptr, 0u, params);
    }

    auto memory::malloc_debug(alloc_size_t size, std::uint32_t params, const char* debug_text, std::uint32_t debug_line) -> void*
    {
        return memory::ware_malloc(size, debug_text, debug_line, params);
    }

    void memory::free(void* ptr)
    {
        BENCHMARK();

        if (ptr != nullptr)
        {
            // 0x00476D90 checks external ranges before reading a header.
            // Ordinary pools 1..15 can occupy part of an external arena.
            // The EXE visits five adjacent pointers per iteration (indices
            // 1..5, 6..10, 11..15), all in the table at 0x00A84C20.
            for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(pool_type::count); ++i)
            {
                const auto* external = memory::pool_infos_[i].override_info;
                if (!external || !external->contains(ptr))
                {
                    continue;
                }

                bool nested = false;
                for (std::uint32_t j = 1; j < static_cast<std::uint32_t>(pool_type::count); ++j)
                {
                    const auto* pool = memory::registered_pool(static_cast<pool_type>(j));
                    if (pool && pool->is_inside_initial_zone(ptr))
                    {
                        nested = true;
                        break;
                    }
                }

                if (!nested)
                {
                    external->release_memory(ptr);
                    return;
                }
            }

            char magic = memory_pool::allocation_magic(ptr);

            if (magic == memory_pool::alloc_magic)
            {
                memory::registered_pool(static_cast<pool_type>(memory_pool::allocation_pool(ptr)))->release_memory(ptr);
#if !defined(USE_HYPER_MEMORY)
                // 0x00476F65 checks the main pool even when another pool owned ptr.
                if (memory::initialized_ && !memory::registered_pool(pool_type::main)->has_allocations())
                {
                    memory::close();
                }
#endif
            }
            else
            {
                // Only the project streamer marks spill buffers with 0x69.
                // Never pass an unrecognised header to an unrelated game callback.
                if (magic == memory_pool::alloc_override_magic &&
                    memory_pool::allocation_pool(ptr) == static_cast<char>(pool_type::streamer))
                {
                    const auto* owner = memory::pool_infos_[static_cast<std::uint32_t>(pool_type::streamer)].override_info;
                    if (owner && owner->uses_release(&ts_memory_pool::override_free))
                    {
                        owner->release_memory(ptr);
                        return;
                    }
                }

                HYPER_FAIL("Attempting to free memory at address 0x%08X that was not allocated with any memory pool, or was already freed, or the memory heap is corrupted", reinterpret_cast<uintptr_t>(ptr));
            }
        }
    }
}
