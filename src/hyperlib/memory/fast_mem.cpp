#include <hyperlib/memory/memory.hpp>
#include <hyperlib/memory/fast_mem.hpp>

namespace hyper
{
    // Native 0x00698FB0 (fast_mem::emergency_initialization), evidence ev_7b8e9130765eefa1f902d9bf7d24abf72e21d893b5867cd4dfc472aa46becc60.
    // Native path: writes bytes = 0x232000, name = "gFastMem" @ 0x009E2F64, expansion_size = 0x2000, track_max = 0x19C.
    void fast_mem::emergency_initialization(std::uint32_t& bytes, const char*& name, std::uint32_t& expansion_size, std::uint32_t& track_max)
    {
        bytes = 0x232000u;
#if defined(USE_HYPER_MEMORY)
        name = "gFastMem";
#else
        // External allocators can observe the identity of the debug-name pointer.
        name = reinterpret_cast<const char*>(0x009E2F64);
#endif
        expansion_size = 0x2000u;
        track_max = 0x19Cu;
    }

    // 0x00609D20. Expandable heaps write a header even on allocation failure.
    void fast_mem::core_setup()
    {
        if (this->expansion_size_ != 0u)
        {
            call_function<void(__thiscall*)(fast_mem*)>(0x00609D20)(this);
            return;
        }

        for (std::uint32_t i = 0u; i < std::size(this->free_lists_); ++i)
        {
            this->free_lists_[i] = nullptr;
            this->alloc_[i] = 0u;
            this->avail_[i] = 0u;
        }

        this->block_ = reinterpret_cast<fast_mem::block_desc*>(this->core_alloc(this->bytes_, this->name_));

        // A fixed heap leaves used_ untouched even if the allocator returns null.
        this->inited_ = true;
    }

    void fast_mem::init()
    {
        if (!this->inited_)
        {
            fast_mem::emergency_initialization(this->bytes_, this->name_, this->expansion_size_, this->track_max_);

            this->core_setup();
        }
    }

    void fast_mem::deinit()
    {
        if (this->inited_)
        {
            for (fast_mem::block_desc* desc = this->block_; desc != nullptr; /* empty */)
            {
                fast_mem::block_desc* next = nullptr;

                if (this->expansion_size_ != 0u)
                {
                    next = desc->next;
                }

                this->core_free(desc);

                desc = next;
            }

            this->alloc_over_ = 0u;
            this->name_ = nullptr;
            this->block_ = nullptr;
            this->bytes_ = 0u;
            this->used_ = 0u;
            this->donated_ = 0u;
            this->expansion_size_ = 0u;
            this->inited_ = false;

            for (std::uint32_t i = 0u; i < std::size(this->free_lists_); ++i)
            {
                this->free_lists_[i] = nullptr;
                this->alloc_[i] = 0u;
                this->avail_[i] = 0u;
            }
        }
    }

    // 0x00609F50. Hand exceptional layouts to the original before changing any lists.
    bool fast_mem::assign_to_free(std::uint32_t size)
    {
        if (size == 0u || this->used_ > this->bytes_ || this->block_ == nullptr ||
            (size > this->bytes_ - this->used_ && this->expansion_size_ != 0u &&
             (this->expansion_size_ < sizeof(block_desc) || size > this->expansion_size_ - sizeof(block_desc))))
        {
            return call_function<bool(__thiscall*)(fast_mem*, std::uint32_t)>(0x00609F50)(this, size);
        }

        if (this->bytes_ < this->used_ + size)
        {
            if (this->bytes_ - this->used_ > 0x10u && !math::is_aligned(this->used_, 0x20u))
            {
                this->assign_to_free(0x10u);
            }

            while (this->bytes_ - this->used_ > 0x20u)
            {
                this->assign_to_free(0x20u);
            }

            if (!this->split_or_expand(size))
            {
                return false;
            }
        }

        auto* ptr = reinterpret_cast<std::uint8_t*>(this->block_) + this->used_;
        this->used_ += size;
        this->free(ptr, size, nullptr);
        return true;
    }

    // 0x006052F0 consumes one stack argument but always allocates the configured block size.
    bool fast_mem::split_or_expand(std::uint32_t)
    {
        if (this->expansion_size_ != 0u && this->locks_ == 0u)
        {
            fast_mem::block_desc* desc = reinterpret_cast<fast_mem::block_desc*>(this->core_alloc(this->expansion_size_, this->name_));

            if (desc != nullptr)
            {
                desc->next = this->block_;
                desc->size = this->expansion_size_;

                this->block_ = desc;
                this->bytes_ = this->expansion_size_;
                this->used_ = sizeof(fast_mem::block_desc);

                return true;
            }
        }

        return false;
    }

    // 0x0060A020. Padding can itself switch blocks. The final placement does
    // not restart alignment when it expands the heap.
    bool fast_mem::create_block(std::uint32_t list_index)
    {
        this->init();

        const std::uint32_t block_size = (list_index + 1u) << 4;
        if ((block_size & (block_size - 1u)) != 0u)
        {
            return this->assign_to_free(block_size);
        }

        if (list_index > 0u && !math::is_aligned(this->used_, 0x20u) && !this->assign_to_free(0x10u))
        {
            return false;
        }

        if (list_index > 1u)
        {
            for (unsigned attempt = 0; attempt < 3 && !math::is_aligned(this->used_, 0x40u); ++attempt)
            {
                if (!this->assign_to_free(0x20u))
                {
                    return false;
                }
            }
        }

        if (list_index > 3u)
        {
            const std::uint32_t mask = (block_size - 1u) & 0x7Fu;
            while ((this->used_ & mask) != 0u)
            {
                if (!this->assign_to_free(0x40u))
                {
                    return false;
                }
            }
        }

        return this->assign_to_free(block_size);
    }

    auto fast_mem::core_alloc(alloc_size_t size, const char* debug_name) -> void*
    {
        if (this->allocator_ != nullptr)
        {
            ea_allocator::tag_value_pair pairs[3]{};

            pairs[0].next = &pairs[1];
            pairs[1].next = &pairs[2];

            pairs[0].tag = ea_allocator::tag_type::start_from_bottom;
            pairs[1].tag = ea_allocator::tag_type::debug_name;

            pairs[0].value.vint = 1;
            pairs[1].value.pointer = debug_name;

            return this->allocator_->alloc(size, pairs);
        }

        // 0x00477230 passes null debug text and line zero in every configuration.
        return memory::malloc(size, 0u);
    }

    // Native large-block free: 0x00476D70 (large-block free path, reconstructed as memory::free), evidence
    // ev_0f86e10ce57e8b65244e4404b64cda6e200c6e177cf858fd1c74cbc3f0bafd68; used when allocator_ == nullptr. EA path:
    // allocator_ vtable+4(ptr, 0) (native (**(*allocator + 4))(ptr, 0)). Contract 0x00476D70 (pool lookup by
    // 0xA84B24..0xA84C24, magic checks) is reconstructed separately in memory::free.
    void fast_mem::core_free(void* ptr)
    {
        if (this->allocator_ == nullptr)
        {
            memory::free(ptr);
        }
        else
        {
            this->allocator_->free(ptr, 0u);
        }
    }

    fast_mem::~fast_mem()
    {
        if (this->block_ != nullptr)
        {
            this->deinit();
        }
    }

    // 0x0060BA70. Zero underflows the native list index. Large allocations
    // are cleared unconditionally, including on failure. Preserve both paths.
    auto fast_mem::malloc(alloc_size_t size, const char* debug_name) -> void*
    {
        if (size == 0u || size > 0x400u)
        {
            return call_function<void*(__thiscall*)(fast_mem*, alloc_size_t, const char*)>(0x0060BA70)(this, size, debug_name);
        }

        const auto list_index = static_cast<std::uint32_t>((size - 1u) >> 4);
        if (this->free_lists_[list_index] == nullptr)
        {
            // A failed refill reports OOM and faults in the EXE. Choose the
            // original entry before padding changes any lists if we might
            // need to allocate. Never retry after a partially drained block.
            const std::uint32_t slot = (list_index + 1u) << 4;
            const std::uint32_t mask = (slot & (slot - 1u)) == 0u ? (slot - 1u) & 0x7Fu : 0u;
            if (!this->inited_ || !this->block_ || !math::is_aligned(this->used_, 0x10u) ||
                this->used_ > this->bytes_ || this->bytes_ - this->used_ < ((0u - this->used_) & mask) + slot)
            {
                return call_function<void*(__thiscall*)(fast_mem*, alloc_size_t, const char*)>(0x0060BA70)(this, size, debug_name);
            }

            // In a 16-byte aligned, fitting range no padding step can expand or fail.
            this->create_block(list_index);
        }

        auto* block = this->free_lists_[list_index];
        this->free_lists_[list_index] = block->next;
        ::memset(block, 0, size);

        return block;
    }

    void fast_mem::free(void* ptr, alloc_size_t size, const char* debug_name)
    {
        if (ptr == nullptr || size == 0u)
        {
            return;
        }

        if (size <= 0x400u)
        {
            std::uint32_t list_index = static_cast<std::uint32_t>((size - 1u) >> 4);

            fast_mem::free_block* block = reinterpret_cast<fast_mem::free_block*>(ptr);

            block->next = this->free_lists_[list_index];

            this->free_lists_[list_index] = block;
        }
        else
        {
            this->core_free(ptr);
        }
    }
}
