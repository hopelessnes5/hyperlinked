#include <hyperlib/memory/slot_pool.hpp>

namespace hyper
{
    constexpr auto slot_pool::header_size() -> alloc_size_t
    {
        return sizeof(slot_pool) - sizeof(slot_pool::slots_);
    }

    slot_pool::slot_pool() :
        next_(nullptr),
        name_(nullptr),
        free_(nullptr),
        flags_(),
        alloc_count_(0u),
        most_alloc_count_(0u),
        pool_type_(static_cast<memory::pool_type>(0u)),
        slot_count_(0u),
        slot_size_(0u),
        slot_total_(0u)
    {
    }

    slot_pool::slot_pool(alloc_size_t slot_size, alloc_size_t slot_count, const char* name, memory::pool_type type) :
        next_(nullptr),
        name_(name),
        free_(nullptr),
        flags_(flags::overflow_if_full | flags::zero_allocated_memory | flags::warn_if_nonempty_delete),
        alloc_count_(0u),
        most_alloc_count_(0u),
        pool_type_(type),
        slot_count_(slot_count),
        slot_size_(slot_size),
        slot_total_(slot_count)
    {
        this->flush();
    }

    slot_pool::~slot_pool()
    {
        // #TODO
    }

    // Native 0x0046F470 (ev_730d9ee9d104e0db9cf66b2f1f0f9cf1b11c0727c3ff97630a9d02386653a488):
    // walks next_ chain, rebuilds a separate free_ list per block, clears alloc_count_ on root only.
    // Callers (rea-temp/slot-pool-flush-callers-2026-12-23.json): 0x0047759A on a fresh singleton pool;
    // 0x00474C40 <- call at 0x0078205F inside 0x00782050, followed immediately by 0x00477BD0/0x004778B0
    // which walks and frees the next_ chain (expansion of that pool at flush time is not proven).
    // Project keeps a root-linked list across blocks (intentional divergence, e4ecb6e, NOT native);
    // preserved unchanged: no observed native consumer reads expansion block->free_.
    void slot_pool::flush()
    {
        this->free_ = nullptr;
        entry** next_free = &this->free_;

        for (slot_pool* pool = this; pool != nullptr; pool = pool->next_)
        {
            std::uint32_t count = pool->slot_count_;
            std::uint32_t size = pool->slot_size_;

            pool->free_ = nullptr;

            if (count > 0u)
            {
                entry* current = pool->slots_;
                *next_free = current;

                for (std::uint32_t i = 1u; i < count; ++i)
                {
                    current = current->next = reinterpret_cast<entry*>(reinterpret_cast<uintptr_t>(pool->slots_) + size * i);
                }

                current->next = nullptr;
                next_free = &current->next;
            }
        }

        this->alloc_count_ = 0u;
    }

    auto slot_pool::malloc_fast() -> void*
    {
        entry* result = this->free_;

        if (result != nullptr)
        {
            this->free_ = result->next;
            this->alloc_count_++;
        }

        return result;
    }

    auto slot_pool::malloc() -> void*
    {
        if (this->free_ == nullptr)
        {
            if ((this->flags_ & flags::warn_if_overflow) != 0)
            {
                PRINT_WARNING("Warning: trying to allocate a slot at pool \"%s\" which is out of free entries!", this->name_);
            }

            if ((this->flags_ & flags::overflow_if_full) != 0)
            {
                this->expand((this->slot_count_ >> 2) + 1);
            }
            else
            {
                return nullptr;
            }
        }

        entry* result = this->free_;

        if (result != nullptr)
        {
            this->free_ = result->next;

            this->alloc_count_++;

            if ((this->flags_ & flags::zero_allocated_memory) != 0)
            {
                ::memset(result, 0, this->slot_size_);
            }
        }

        return result;
    }

    auto slot_pool::malloc_array(alloc_size_t count, entry** last_slot) -> entry*
    {
        if (count == 0u)
        {
            return nullptr;
        }

        // A linked allocation needs room for its entry pointer. In particular,
        // avoid subtracting sizeof(entry) from an invalid smaller slot size.
        if (this->slot_size_ < sizeof(entry))
        {
            return nullptr;
        }

        if (this->free_slots() < count)
        {
            if ((this->flags_ & flags::warn_if_overflow) != 0)
            {
                PRINT_WARNING("Warning: trying to allocate a slot at pool \"%s\" which is out of free entries!", this->name_);
            }

            if ((this->flags_ & flags::overflow_if_full) != 0)
            {
                this->expand(math::max(count, (this->slot_count_ >> 2) + 1));
            }
            else
            {
                return nullptr;
            }
        }

        entry* result = this->free_;

        if (result == nullptr)
        {
            return nullptr;
        }

        entry* last = result;

        for (alloc_size_t i = count - 1; i > 0; --i)
        {
            last = last->next;

            if (last == nullptr)
            {
                return nullptr;
            }
        }

        this->free_ = last->next;

        last->next = nullptr;

        if (last_slot != nullptr)
        {
            *last_slot = last;
        }

        this->alloc_count_ += count;

        if ((this->flags_ & flags::zero_allocated_memory) != 0)
        {
            size_t size = static_cast<size_t>(this->slot_size_) - sizeof(entry);

            if (size > 0)
            {
                for (entry* i = result; i != nullptr; i = i->next)
                {
                    ::memset(i + 1, 0, size);
                }
            }
        }

        return result;
    }

    void slot_pool::free(void* ptr)
    {
        ASSERT(this->get_slot_number(ptr) < this->slot_total_);

        this->alloc_count_--;

        reinterpret_cast<entry*>(ptr)->next = this->free_;

        this->free_ = reinterpret_cast<entry*>(ptr);
    }

    void slot_pool::free_array(entry* first_slot, entry** last_slot)
    {
        if (first_slot != nullptr)
        {
            if (last_slot != nullptr)
            {
                *last_slot = nullptr;
            }

            entry* last = first_slot;

            while (last->next != nullptr)
            {
                last = last->next;

                this->alloc_count_--;
            }

            this->alloc_count_--;

            last->next = this->free_;

            this->free_ = first_slot;
        }
    }

    void slot_pool::expand(alloc_size_t extra_slot_count)
    {
        if (extra_slot_count == 0u)
        {
            return;
        }

        if (extra_slot_count > std::numeric_limits<alloc_size_t>::max() - this->slot_total_)
        {
            return;
        }

        slot_pool* pool = slot_pool_manager::new_slot_pool(this->slot_size_, extra_slot_count, this->name_, this->pool_type_);

        if (pool == nullptr)
        {
            return;
        }

        pool->flags_ = this->flags_;

        if (this->next_ == nullptr)
        {
            this->next_ = pool;
        }
        else
        {
            slot_pool* next = this->next_;

            while (next->next_ != nullptr)
            {
                next = next->next_;
            }

            next->next_ = pool;
        }

        uintptr_t last = reinterpret_cast<uintptr_t>(pool->slots_) + this->slot_size_ * (extra_slot_count - 1u);

        reinterpret_cast<entry*>(last)->next = this->free_;

        this->free_ = pool->free_;

        pool->free_ = nullptr;

        this->slot_total_ += extra_slot_count;
    }

    auto slot_pool::get_slot(alloc_size_t index) -> void*
    {
        if (index < this->slot_total_)
        {
            for (slot_pool* i = this; i != nullptr; i = i->next_)
            {
                if (index < i->slot_count_)
                {
                    return reinterpret_cast<void*>(reinterpret_cast<uintptr_t>(i->slots_) + i->slot_size_ * index);
                }

                index -= i->slot_count_;
            }
        }

        return nullptr;
    }

    auto slot_pool::get_slot_number(const void* ptr) const -> alloc_size_t
    {
        alloc_size_t offset = 0;

        for (const slot_pool* pool = this; pool != nullptr; pool = pool->next_)
        {
            // Empty blocks contain no slots. A zero stride cannot describe a slot.
            if (pool->slot_count_ == 0u || pool->slot_size_ == 0u)
            {
                offset += pool->slot_count_;
                continue;
            }

            uintptr_t difference = reinterpret_cast<uintptr_t>(ptr) - reinterpret_cast<uintptr_t>(pool->slots_);

            alloc_size_t index = static_cast<alloc_size_t>(difference / pool->slot_size_);

            if (index < pool->slot_count_)
            {
                return offset + index;
            }

            offset += pool->slot_count_;
        }

        return std::numeric_limits<alloc_size_t>::max();
    }

    auto slot_pool::get_allocated_slot(alloc_size_t index) -> void*
    {
        if (this->slot_total_ == 0u || index >= this->slot_total_)
        {
            return nullptr;
        }

        std::uint32_t params = memory::create_allocation_params(memory::pool_type::main, true, false, 0x00u, 0x00u);
#if defined(_DEBUG)
        span<bool> alloc_table(reinterpret_cast<bool*>(memory::malloc_debug(this->slot_total_, params, __FILE__, __LINE__)), this->slot_total_);
#else
        span<bool> alloc_table(reinterpret_cast<bool*>(memory::malloc(this->slot_total_, params)), this->slot_total_);
#endif
        if (alloc_table.begin() == nullptr)
        {
            return nullptr;
        }

        alloc_table.clear();

        for (const entry* i = this->free_; i != nullptr; i = i->next)
        {
            const auto slot = this->get_slot_number(i);
            if (slot >= this->slot_total_)
            {
                memory::free(alloc_table.begin());
                return nullptr;
            }
            alloc_table[slot] = true;
        }

        void* result = nullptr;

        for (size_t i = 0, k = 0; i < alloc_table.length(); ++i)
        {
            if (!alloc_table[i] && k++ == index)
            {
                const slot_pool* pool = this;

                while (i >= pool->slot_count_)
                {
                    i -= pool->slot_count_;

                    pool = pool->next_;
                }

                result = reinterpret_cast<void*>(reinterpret_cast<uintptr_t>(pool->slots_) + this->slot_size_ * i);
                break;
            }
        }

        memory::free(alloc_table.begin());

        return result;
    }

    // Native 0x004770C0 (ev_92535d78821198e71e26053a23bef3e6f3f5e6e7240ff50f692ac57f3580f76f, __thiscall void(), RET).
    // Phase 1: for each expansion b in next_, set b->alloc_count_ = b->slot_count_.
    // Phase 2 (instr ev_f972353b..., 0x4770F0..0x477141): for each candidate b in next_ (base=0),
    //   scan forward from b over scanned s; index = (uint)((int)e - (int)s - 0x30) / b->slot_size_ (unsigned div);
    //   if (int)index in [0, s->slot_count_) then if (int)(index+base) in [0, b->slot_count_) b->alloc_count_--,
    //   else break to next candidate; else base += s->slot_count_ and continue scan.
    // Phase 3 (0x477143..0x47720E): for curr=next_ with alloc_count_==0, scan forward from curr with base=0 and
    //   unlink matching slots from root free_ using the same candidate/scanned bounds with candidate=curr;
    //   then slot_total_ -= curr->slot_count_, prev->next_ = curr->next_, call 0x00476D70(curr).
    // NOT native: (1) project checks each expansion i only against its own slot_size_/slot_count_ (uintptr_t diff,
    //   no nested candidate/forward scan with base, no signed index>=0 / (index+base)>=0 or (index+base)<candidate bound;
    //   relies on unsigned underflow for foreign blocks); equivalent only for uniform layout where a slot lies in its own block.
    // (2) flush divergence (e4ecb6e, root-linked free list): native trim reads only root free_, so under native
    //   per-block lists it would leave expansions; project trim removes them as fully free (HYPERLIB_MEMORY_STREAMER.md:108,112).
    // 0x00476D70 is bFree; memory::free(curr) is its project reconstruction (done, separate dependency).
    void slot_pool::trim()
    {
        if (this->next_ != nullptr)
        {
            for (slot_pool* i = this->next_; i != nullptr; i = i->next_)
            {
                i->alloc_count_ = i->slot_count_;
            }

            for (entry* e = this->free_; e != nullptr; e = e->next)
            {
                for (slot_pool* i = this->next_; i != nullptr; i = i->next_)
                {
                    uintptr_t difference = reinterpret_cast<uintptr_t>(e) - reinterpret_cast<uintptr_t>(i->slots_);

                    alloc_size_t index = static_cast<alloc_size_t>(difference / i->slot_size_);

                    if (index < i->slot_count_)
                    {
                        i->alloc_count_--;

                        break;
                    }
                }
            }

            slot_pool* prev = this;
            slot_pool* curr = this->next_;

            while (curr != nullptr)
            {
                if (curr->alloc_count_ == 0u)
                {
                    entry* free = this->free_;
                    entry** dst = &this->free_;

                    while (free != nullptr)
                    {
                        uintptr_t difference = reinterpret_cast<uintptr_t>(free) - reinterpret_cast<uintptr_t>(curr->slots_);

                        alloc_size_t index = static_cast<alloc_size_t>(difference / curr->slot_size_);

                        if (index < curr->slot_count_)
                        {
                            *dst = free->next;
                        }
                        else
                        {
                            dst = &free->next;
                        }

                        free = free->next;
                    }

                    this->slot_total_ -= curr->slot_count_;

                    prev->next_ = curr->next_;

                    memory::free(curr);

                    curr = prev->next_;
                }
                else
                {
                    prev = curr;
                    curr = curr->next_;
                }
            }
        }
    }

    auto slot_pool_manager::new_slot_pool(alloc_size_t slot_size, alloc_size_t slot_count, const char* name, memory::pool_type type) -> slot_pool*
    {
        constexpr alloc_size_t max_size = std::numeric_limits<alloc_size_t>::max();
        constexpr alloc_size_t alignment = sizeof(uintptr_t);

        // flush() writes an entry link into every slot, so a nonempty pool
        // must reserve storage for at least one aligned link per slot.
        if (slot_count != 0u && slot_size == 0u)
        {
            return nullptr;
        }

        if (slot_size > max_size - (alignment - 1u))
        {
            return nullptr;
        }

        slot_size = math::align_pow_2(slot_size, alignment);

        if (slot_size != 0u && slot_count > (max_size - slot_pool::header_size()) / slot_size)
        {
            return nullptr;
        }

        std::uint32_t params = memory::create_allocation_params(type, true, true, 0x10u, 0x00u);
#if defined(_DEBUG)
        slot_pool* pool = reinterpret_cast<slot_pool*>(memory::malloc_debug(slot_pool::header_size() + slot_size * slot_count, params, __FILE__, __LINE__));
#else
        slot_pool* pool = reinterpret_cast<slot_pool*>(memory::malloc(slot_pool::header_size() + slot_size * slot_count, params));
#endif
        if (pool != nullptr)
        {
            new (pool) slot_pool(slot_size, slot_count, name, type);
        }

        return pool;
    }

    void slot_pool_manager::delete_slot_pool(slot_pool* pool)
    {
        if (pool != nullptr)
        {
            if ((pool->get_flags() & slot_pool::flags::warn_if_nonempty_delete) != 0 && pool->alloc_slots() > 0u)
            {
                PRINT_WARNING("Warning: deleting slot pool \"%s\" when it has 1 or more allocated slots!", pool->name());
            }

            do
            {
                slot_pool* next = pool->next();

                memory::free(pool);

                pool = next;

            } while (pool != nullptr);
        }
    }
}
