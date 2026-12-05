#include <hyperlib/memory/slot_pool.hpp>

#include <cstdio>
#include <cstdlib>

namespace hyper
{
    auto memory::malloc(alloc_size_t size, std::uint32_t) -> void* { return std::malloc(size); }
    auto memory::malloc_debug(alloc_size_t size, std::uint32_t, const char*, std::uint32_t) -> void* { return std::malloc(size); }
    void memory::free(void* ptr) { std::free(ptr); }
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

static void check_pool(alloc_size_t initial, alloc_size_t count)
{
    using namespace hyper;
    slot_pool* pool = slot_pool_manager::new_slot_pool(8, initial, "test", memory::pool_type::main);
    check(pool != nullptr, "create pool");
    for (alloc_size_t i = 0; i < count; ++i)
        check(pool->malloc() != nullptr, "initial allocation");
    check(pool->total_slots() == count && pool->alloc_slots() == count, "initial counts");

    pool->flush();
    pool->flush();
    check(pool->total_slots() == count && pool->free_slots() == count && pool->alloc_slots() == 0, "counts after flush");
    check(pool->get_allocated_slot(0) == nullptr, "all slots free after flush");

    slot_pool::entry* last = nullptr;
    slot_pool::entry* entry = pool->malloc_array(count, &last);
    if (count == 0)
        check(entry == nullptr, "empty allocation");
    else
        check(last == pool->get_slot(count - 1), "last slot");
    for (alloc_size_t i = 0; i < count; ++i)
    {
        check(entry == pool->get_slot(i), "array order");
        check(pool->get_allocated_slot(i) == entry, "allocated slot lookup");
        entry = entry->next;
    }
    check(entry == nullptr, "array termination");

    pool->flush();
    for (alloc_size_t i = 0; i < count; ++i)
        check(pool->malloc() == pool->get_slot(i), "single allocation order");
    check(pool->total_slots() == count, "no unnecessary expansion");
    pool->flush();
    pool->trim();
    check(pool->total_slots() == initial && pool->free_slots() == initial, "trim after flush");
    slot_pool_manager::delete_slot_pool(pool);
}

int main()
{
    check_pool(1, 2);
    check_pool(0, 0);
    check_pool(0, 3);
    check_pool(2, 6);
    std::puts("slot_pool flush tests passed");
}
