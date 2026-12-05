#include <hyperlib/memory/frame_pool.hpp>
#include <hyperlib/memory/memory.hpp>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <malloc.h>

static bool fail_allocation = false;
static int live_allocations = 0;
static int allocation_attempts = 0;

namespace hyper
{
    auto memory::malloc(alloc_size_t size, std::uint32_t) -> void*
    {
        ++allocation_attempts;
        if (fail_allocation) return nullptr;
        void* result = _aligned_malloc(size, 16);
        if (result != nullptr) ++live_allocations;
        return result;
    }
    auto memory::malloc_debug(alloc_size_t size, std::uint32_t params, const char*, std::uint32_t) -> void*
    {
        return memory::malloc(size, params);
    }
    void memory::free(void* ptr)
    {
        if (ptr != nullptr) --live_allocations;
        _aligned_free(ptr);
    }
    void logging::log(const char*, ...) {}
}

static void check(bool condition, const char* message)
{
    if (!condition)
    {
        std::fprintf(stderr, "FAIL: %s\n", message);
        std::abort();
    }
}

int main()
{
    {
        hyper::frame_pool pool;
        pool.init(64);
        auto* first = static_cast<unsigned char*>(pool.malloc(16));
        check(first != nullptr && live_allocations == 1, "initial allocation");
        std::memset(first, 0x5a, 16);
        const auto initial_size = pool.heap_size();
        const auto remaining = pool.free_left();
        check(remaining >= 16, "initial remaining capacity");

        fail_allocation = true;
        check(pool.malloc(initial_size) == nullptr, "failed expansion returns null");
        check(pool.malloc(initial_size) == nullptr, "repeated failure returns null");
        check(pool.heap_size() == initial_size && pool.free_left() == remaining && live_allocations == 1, "failure preserves pool state");
        for (int i = 0; i < 16; ++i) check(first[i] == 0x5a, "failure preserves old data");
        const int attempts = allocation_attempts;
        check(pool.malloc(1) != nullptr && pool.free_left() == remaining - 16 && allocation_attempts == attempts, "remaining capacity remains usable");

        fail_allocation = false;
        check(pool.malloc(initial_size) != nullptr && live_allocations == 2, "retry expands pool");
        for (int i = 0; i < 16; ++i) check(first[i] == 0x5a, "retry preserves old data");
        pool.reset();
        check(pool.heap_size() == initial_size && pool.free_left() == initial_size && live_allocations == 1, "reset frees expansion");
        pool.destroy();
        check(pool.heap_size() == 0 && pool.free_left() == 0 && live_allocations == 0, "destroy frees all buffers");
    }
    check(live_allocations == 0, "destructor leaves no allocations");
    std::puts("frame pool failure and retry passed");
}
