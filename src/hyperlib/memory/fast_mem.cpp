#include <hyperlib/memory/memory.hpp>
#include <hyperlib/memory/fast_mem.hpp>

namespace hyper
{
    // Native 0x00698FB0 (fast_mem::emergency_initialization), evidence ev_7b8e9130765eefa1f902d9bf7d24abf72e21d893b5867cd4dfc472aa46becc60.
    // Native path: writes bytes = 0x232000, name = "gFastMem" @ 0x009E2F64, expansion_size = 0x2000, track_max = 0x19C.
    void fast_mem::emergency_initialization(std::uint32_t& bytes, const char*& name, std::uint32_t& expansion_size, std::uint32_t& track_max)
    {
        bytes = 0x232000u;
        name = "gFastMem";
        expansion_size = 0x2000u;
        track_max = 0x19Cu;
    }

    // Native 0x00609D20 (fast_mem::core_setup), evidence ev_42edfd42ab8a54199817e43b570af9bf0a0c8ba9463b3f8068ef3a98d476cce0.
    // Native path: zero 0x40 dwords in free_lists_ (+0x00), alloc_ (+0x120), avail_ (+0x220); block_ = 0x00605240(bytes_ @ +0x114, name_ @ +0x100);
    // if expansion_size_ (+0x104) != 0: block_->next = 0, block_->size = bytes_, used_ (+0x118) = 0x10; always inited_ (+0x10C) = 1.
    // Native has no bytes_ < sizeof(block_desc) check and no null check on block_. Project defensive differences (not native):
    // (1) early return when bytes_ < sizeof(block_desc) (block_ = nullptr, inited_ = false);
    // (2) if core_alloc returns nullptr, return with inited_ = false, used_ = 0 instead of native unconditional inited_ = 1 and, when expansion_size_ != 0, a null dereference.
    // Separate dependency: 0x00605240 (core_alloc) contract confirmed by static disassembly (rea-temp/native_00605240.txt), tracked separately.
    void fast_mem::core_setup()
    {
        if (this->bytes_ < sizeof(fast_mem::block_desc))
        {
            this->block_ = nullptr;
            this->inited_ = false;
            return;
        }

        for (std::uint32_t i = 0u; i < std::size(this->free_lists_); ++i)
        {
            this->free_lists_[i] = nullptr;
            this->alloc_[i] = 0u;
            this->avail_[i] = 0u;
        }

        this->block_ = reinterpret_cast<fast_mem::block_desc*>(this->core_alloc(this->bytes_, this->name_));

        if (this->block_ == nullptr)
        {
            this->inited_ = false;
            this->used_ = 0u;
            return;
        }

        if (this->expansion_size_ != 0u)
        {
            fast_mem::block_desc* desc = this->block_;

            desc->next = nullptr;
            desc->size = this->bytes_;

            this->used_ = sizeof(fast_mem::block_desc);
        }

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

    // Native 0x00609F50 (fast_mem::assign_to_free), evidence ev_6fdde57bac82146980e3d41720c0f74548fb3937eef35b9e5a4bf84fad89a57f.
    // Native path: if no room, pad one 0x10 when bytes_-used_>0x10 && (used_&0x1f)!=0, drain 0x20 blocks while bytes_-used_>0x20,
    // then call split_or_expand(size) (0x006052F0) and return 0 on failure; place at block_+used_, used_+=size; size<0x401 => LIFO
    // push to free_lists_[(size-1)>>4] and return 1; else allocator_==0 => 0x00476D70(ptr) else (*(*allocator_+4))(ptr,0), return 1.
    // Project defensive differences (not native): (1) unconditional pre-placement bounds/block null check after expansion in this
    // function; (2) fast_mem::free/malloc (called for placement) reject size==0, whereas native assign_to_free would compute
    // (0-1)>>4 for a zero-sized small block; (3) drain conditions also require used_ <= bytes_. Internal recursive
    // assign_to_free(0x10/0x20) return values are ignored, matching native.
    bool fast_mem::assign_to_free(std::uint32_t size)
    {
        if (this->used_ > this->bytes_ || size > this->bytes_ - this->used_)
        {
            if (this->used_ <= this->bytes_ && this->bytes_ - this->used_ > 0x10u && !math::is_aligned(this->used_, 0x20u))
            {
                this->assign_to_free(0x10u);
            }

            while (this->used_ <= this->bytes_ && this->bytes_ - this->used_ > 0x20u)
            {
                this->assign_to_free(0x20u);
            }

            if (!this->split_or_expand(size))
            {
                return false;
            }
        }

        if (this->block_ == nullptr || this->used_ > this->bytes_ || size > this->bytes_ - this->used_)
        {
            return false;
        }

        std::uint8_t* ptr = reinterpret_cast<std::uint8_t*>(this->block_) + this->used_;

        this->used_ += size;

        this->free(ptr, size, nullptr);
        return true;
    }

    // Native 0x006052F0 (fast_mem::split_or_expand), evidence ev_fe305433d054f1076fc35554628ce8dc3ac7edab6f2d119b76e62e1c9d821541.
    // Instruction listing ev_1b1a3be10e5a556347819aebff5e79691462e2ef314c5c3741404cc067aba148 (29 instructions, RET 0x4).
    // Native signature: __thiscall bool(/*unused stack arg*/); the stack size argument is not read by the native body.
    // Native path: if expansion_size_ (+0x104) != 0 && locks_ (+0x108) == 0:
    //   desc = 0x00605240(core_alloc)(expansion_size_, name_ (+0x100));
    //   if desc != nullptr: desc->next = block_ (+0x110), desc->size = expansion_size_,
    //     block_ = desc, bytes_ (+0x114) = expansion_size_, used_ (+0x118) = 0x10, return 1;
    // else return 0.
    // Native has no capacity check (no `size <= expansion_size_ - sizeof(block_desc)` guard).
    // Project defensive difference (not native): before core_alloc, reject when expansion_size_ < sizeof(block_desc) or
    // size > expansion_size_ - sizeof(block_desc); this uses the `size` parameter that native ignores.
    // Separate dependency: 0x00605240 (core_alloc) contract confirmed separately (static disassembly, rea-temp/native_00605240.txt).
    bool fast_mem::split_or_expand(std::uint32_t size)
    {
        if (this->expansion_size_ != 0u && this->locks_ == 0u)
        {
            if (this->expansion_size_ < sizeof(fast_mem::block_desc) ||
                size > this->expansion_size_ - sizeof(fast_mem::block_desc))
            {
                return false;
            }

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

    // Native 0x0060A020 (fast_mem::create_block), evidence ev_73a6ce9d079ab8c8b4c829fd00492a62b9cb287c58f7fccee7caacae250d2385.
    // Instruction listing ev_7d6f3ff139b6d350f152316a3fd8949fb209043e7cb2727ffa489bda23a0661d (84 instructions, RET 0x4).
    // Native signature: __thiscall uint(param_1 = list_index).
    // Native path: if inited_ (+0x10C) == 0: 0x00698FB0(&bytes_ (+0x114), &name_ (+0x100), &expansion_size_ (+0x104), &alloc_over_ (+0x32C)),
    //   then 0x00609D20(); block_size = (param_1 + 1) * 0x10;
    //   if ((block_size & (block_size - 1)) != 0) return 0x00609F50(block_size);
    //   else: if (param_1 > 0 && (used_ (+0x118) & 0x1F) != 0) call 0x00609F50(0x10) (on failure: XOR AL,AL; RET 4);
    //   if (param_1 > 1) call 0x00609F50(0x20) up to 3 times while (used_ & 0x3F) != 0;
    //   if (param_1 > 3) call 0x00609F50(0x40) while (((block_size - 1) & 0x7F) & used_) != 0;
    //   then return 0x00609F50(block_size).
    // Native checks padding returns by AL only (TEST AL,AL / char cast); on padding failure returns uVar3 & 0xFFFFFF00
    // (AL cleared, upper EAX bytes not zeroed; native 0x00609F50 also sets AL only on success). Native has no post-init
    // checks of inited_/block_/used_ alignment (used_ & 0xF),
    // no full-EAX padding return normalization, and no pre-fit/salvage loop.
    // Project defensive differences (not native, commit 6d44afa "Correct fast memory alignment across expansions"):
    // (1) early return when !inited_ || block_ == nullptr || !is_aligned(used_, 0x10) after init();
    // (2) pre-fit check `padding = (align - used_%align)%align; padding <= available && block_size <= available - padding`
    //     before alignment calls, with failure when any padding call returns false;
    // (3) salvage loop draining tail as 0x20/0x10 instead of native direct assign_to_free(block_size) on shortage;
    // (4) check fresh_padding + block_size before split_or_expand instead of native implicit expansion without alignment accounting;
    // (5) return false (full EAX = 0) on refusal instead of native XOR AL,AL only.
    // Separate dependencies (contracts tracked separately): 0x00605240 (core_alloc), 0x00609F50 (assign_to_free),
    // 0x00698FB0 (emergency_initialization), 0x00609D20 (core_setup), 0x006052F0 (split_or_expand, this file).
    bool fast_mem::create_block(std::uint32_t list_index)
    {
        this->init();

        if (!this->inited_ || this->block_ == nullptr || !math::is_aligned(this->used_, 0x10u))
        {
            return false;
        }

        std::uint32_t block_size = (list_index + 1u) << 4;

        if (!math::is_pow_2(block_size))
        {
            return this->assign_to_free(block_size);
        }

        std::uint32_t align = 0x10u;

        if (list_index > 0u)
        {
            align = 0x20u;
        }

        if (list_index > 1u)
        {
            align = 0x40u;
        }

        if (list_index > 3u)
        {
            align = ((block_size - 1u) & 0x7Fu) + 1u;
        }

        for (;;)
        {
            if (this->block_ == nullptr || this->used_ > this->bytes_)
            {
                return false;
            }

            const std::uint32_t padding = (align - (this->used_ % align)) % align;
            const std::uint32_t available = this->bytes_ - this->used_;

            if (padding <= available && block_size <= available - padding)
            {
                if (align >= 0x20u && !math::is_aligned(this->used_, 0x20u) && !this->assign_to_free(0x10u))
                {
                    return false;
                }

                if (align >= 0x40u && !math::is_aligned(this->used_, 0x40u) && !this->assign_to_free(0x20u))
                {
                    return false;
                }

                if (align >= 0x80u && !math::is_aligned(this->used_, 0x80u) && !this->assign_to_free(0x40u))
                {
                    return false;
                }

                // The capacity check above guarantees this allocation cannot
                // switch blocks after the final alignment check.
                return this->assign_to_free(block_size);
            }

            // Keep the original padding size classes when they fit before
            // returning the remaining tail to the smaller free lists.
            if (align >= 0x20u && !math::is_aligned(this->used_, 0x20u) &&
                this->bytes_ - this->used_ >= 0x10u && !this->assign_to_free(0x10u))
            {
                return false;
            }

            if (align >= 0x40u && !math::is_aligned(this->used_, 0x40u) &&
                this->bytes_ - this->used_ >= 0x20u && !this->assign_to_free(0x20u))
            {
                return false;
            }

            if (align >= 0x80u && !math::is_aligned(this->used_, 0x80u) &&
                this->bytes_ - this->used_ >= 0x40u && !this->assign_to_free(0x40u))
            {
                return false;
            }

            // Salvage the tail without allowing an implicit expansion.
            while (this->used_ <= this->bytes_ && this->bytes_ - this->used_ >= 0x20u)
            {
                if (!this->assign_to_free(0x20u))
                {
                    return false;
                }
            }

            if (this->used_ <= this->bytes_ && this->bytes_ - this->used_ >= 0x10u)
            {
                if (!this->assign_to_free(0x10u))
                {
                    return false;
                }
            }

            // Check the fresh block's own alignment padding before expanding.
            const std::uint32_t fresh_used = sizeof(fast_mem::block_desc);
            const std::uint32_t fresh_padding = (align - (fresh_used % align)) % align;
            if (block_size > std::numeric_limits<std::uint32_t>::max() - fresh_padding ||
                !this->split_or_expand(fresh_padding + block_size))
            {
                return false;
            }
        }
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

#if defined(_DEBUG)
        return memory::malloc_debug(size, memory::create_allocation_params(memory::pool_type::main, false, false, 0u, 0u), debug_name, 0u);
#else
        return memory::malloc(size, memory::create_allocation_params(memory::pool_type::main, false, false, 0u, 0u));
#endif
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

    // Native 0x0060BA70 (fast_mem::malloc), evidence ev_91605e0016e78cdc0de905b9a5987b5a76b8dc6b5954bfb494aa25eda799fc5a.
    // Native path: if (param_1 < 0x401) idx = (param_1 - 1) >> 4; if (free_lists_[idx] == 0) call 0x0060A020(idx) (create_block);
    // on create_block failure call 0x00475BD0("Out of Fastmem memory" @ 0x009D7D70, diagnostic, ev_d5d0dd46386d682a59308154a37e75789071c4ff2aa9b18b08fd7c3c6f0351ec)
    // then execute `_DAT_00000000 = 0` (intentional null-deref/crash) and `return 0`; otherwise pop head LIFO
    // (puVar2 = free_lists_[idx]; free_lists_[idx] = *puVar2). If (param_1 >= 0x401) puVar2 = 0x00605240(param_1, param_2)
    // (core_alloc; contract confirmed separately by static disassembly in rea-temp/native_00605240.txt:
    // bMalloc(size,0) when allocator_==0, else EA vtable+0 with
    // start_from_bottom->debug_name->none tags). Then zero `param_1` bytes (dword loop + tail) and return puVar2.
    // Native has no `size == 0` check and no null check on core_alloc result before the zeroing loop.
    // Project protective differences (not native): (1) `size == 0` returns nullptr (native would compute (0-1)>>4 out of free_lists_ bounds);
    // (2) on create_block failure return nullptr instead of 0x00475BD0 diagnostic + intentional null-deref crash;
    // (3) on core_alloc failure return nullptr instead of zeroing through a null pointer;
    // (4) zeroing via std::memset instead of native dword+tail loop (same result). External callees: 0x0060A020 (create_block,
    // separate dependency), 0x00605240 (core_alloc), 0x00475BD0 (diagnostic). 0x0060A020/0x00605240 contract details remain tracked separately.
    auto fast_mem::malloc(alloc_size_t size, const char* debug_name) -> void*
    {
        if (size == 0u)
        {
            return nullptr;
        }

        fast_mem::free_block* block;

        if (size <= 0x400u)
        {
            std::uint32_t list_index = static_cast<std::uint32_t>((size - 1u) >> 4);

            if (this->free_lists_[list_index] == nullptr && !this->create_block(list_index))
            {
                return nullptr;
            }

            block = this->free_lists_[list_index];

            this->free_lists_[list_index] = block->next;
        }
        else
        {
            block = reinterpret_cast<fast_mem::free_block*>(this->core_alloc(size, debug_name));

            if (block == nullptr)
            {
                return nullptr;
            }
        }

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
