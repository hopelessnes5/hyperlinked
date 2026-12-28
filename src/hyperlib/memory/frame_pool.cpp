#include <hyperlib/shared.hpp>
#include <hyperlib/memory/frame_pool.hpp>

namespace hyper
{
    namespace
    {
        // Static frame-buffer arena shared with the native frame_pool helpers
        // (0x00557F80..0x005580E2 and 0x00402850). Pointers are 32-bit addresses.
        auto& buffer_size = *reinterpret_cast<alloc_size_t*>(0x00A8FF2C);
        auto& block_size = *reinterpret_cast<std::uint32_t*>(0x00A8FF28);
        auto& current_block = *reinterpret_cast<std::uintptr_t*>(0x00A8F1E8);
        auto& next_block = *reinterpret_cast<std::uintptr_t*>(0x00A8F1EC);
        auto& cursor = *reinterpret_cast<std::uintptr_t*>(0x00A8FF34);
        auto& limit = *reinterpret_cast<std::uintptr_t*>(0x00A8FF38);
        auto& overflow_flag = *reinterpret_cast<std::uint32_t*>(0x00A8FF44);
        auto& missing_bytes = *reinterpret_cast<std::uint32_t*>(0x00A8FF48);
        auto& peak_missing_bytes = *reinterpret_cast<std::uint32_t*>(0x00A8FF4C);
        auto& reset_count = *reinterpret_cast<std::uint32_t*>(0x00A8FF50);
        auto& peak_used = *reinterpret_cast<std::uint32_t*>(0x00A8FF54);
        auto& last_used = *reinterpret_cast<std::uint32_t*>(0x00A8FF58);
        auto& previous_used = *reinterpret_cast<std::uint32_t*>(0x00A8F1E4);
        auto& active_block = *reinterpret_cast<std::uintptr_t*>(0x00A8FF30);
        auto& pending_flag = *reinterpret_cast<std::uint32_t*>(0x00A8FF40);
        auto& recent_used = *reinterpret_cast<std::uint32_t*>(0x00A8F1E0);
    }

    frame_pool frame_pool::instance{};

    frame_pool::frame_pool() : buffers_(), current_(nullptr), position_(0u)
    {
    }

    frame_pool::~frame_pool()
    {
        this->destroy();
    }

    auto frame_pool::heap_size() const -> alloc_size_t
    {
        alloc_size_t total = 0u;

        for (const frame_buffer* i = this->buffers_.begin(); i != this->buffers_.end(); i = i->next())
        {
            total += i->length;
        }

        return total;
    }

    auto frame_pool::free_left() const -> alloc_size_t
    {
        if (this->current_ == nullptr)
        {
            return 0u;
        }

        return this->current_->length - this->position_;
    }

    void frame_pool::init(alloc_size_t length)
    {
        ASSERT(this->current_ == nullptr);

        length = math::align_pow_2(length, frame_pool::alignment);

        std::uint32_t params = memory::create_allocation_params(memory::pool_type::main, true, false, frame_pool::alignment, 0u);

#if defined(_DEBUG)
        frame_buffer* buffer = reinterpret_cast<frame_buffer*>(memory::malloc_debug(length + sizeof(frame_buffer), params, __FILE__, __LINE__));
#else
        frame_buffer* buffer = reinterpret_cast<frame_buffer*>(memory::malloc(length + sizeof(frame_buffer), params));
#endif
        if (buffer == nullptr)
        {
            return;
        }

        this->buffers_.add(buffer);
        this->current_ = buffer;
        this->position_ = 0u;

        buffer->buffer = reinterpret_cast<char*>(buffer + 1);
        buffer->length = length;
    }

    void frame_pool::destroy()
    {
        for (frame_buffer* i = this->buffers_.begin(); i != this->buffers_.end(); /* empty */)
        {
            frame_buffer* next = i->next();

            memory::free(i);

            i = next;
        }

        this->buffers_.clear();
        this->current_ = nullptr;
        this->position_ = 0u;
    }

    void frame_pool::reset()
    {
        if (this->buffers_.empty())
        {
            this->current_ = nullptr;
            this->position_ = 0u;
            return;
        }

        this->current_ = this->buffers_.begin();
        this->position_ = 0u;

        for (frame_buffer* i = this->current_->next(); i != this->buffers_.end(); /* empty */)
        {
            frame_buffer* next = i->next();

            memory::free(i);

            i = next;
        }

        this->buffers_.clear();
        this->buffers_.add(this->current_);
    }

    auto frame_pool::malloc(alloc_size_t size) -> void*
    {
        size = math::align_pow_2(size, frame_pool::alignment);

        alloc_size_t final_pos = this->position_ + size;

        if (this->current_ != nullptr && final_pos <= this->current_->length)
        {
            char* result = this->current_->buffer + this->position_;

            this->position_ = final_pos;

            return result;
        }
        else
        {
            std::uint32_t params = memory::create_allocation_params(memory::pool_type::main, true, false, frame_pool::alignment, 0u);

            alloc_size_t length = math::max(size, frame_pool::frame_size);

#if defined(_DEBUG)
            frame_buffer* buffer = reinterpret_cast<frame_buffer*>(memory::malloc_debug(length + sizeof(frame_buffer), params, __FILE__, __LINE__));
#else
            frame_buffer* buffer = reinterpret_cast<frame_buffer*>(memory::malloc(length + sizeof(frame_buffer), params));
#endif
            if (buffer == nullptr)
            {
                return nullptr;
            }

            char* result = reinterpret_cast<char*>(buffer + 1);

            this->buffers_.add(buffer);
            this->current_ = buffer;
            this->position_ = size;

            buffer->buffer = result;
            buffer->length = length;

            return result;
        }
    }

    void frame_pool::allocate_buffers(alloc_size_t total_size, std::uint32_t params)
    {
        // 0x00557F90 (ev_fab386c1...): both buffers request the same size; the
        // second argument is forwarded although 0x006A1580 only reads the first.
        buffer_size = total_size;
        const alloc_size_t half_size = (total_size >> 1) & 0x7FFFFFF0u;
        current_block = call_function<std::uintptr_t(__cdecl*)(alloc_size_t, std::uint32_t)>(0x006A1580)(half_size, params);
        next_block = call_function<std::uintptr_t(__cdecl*)(alloc_size_t, std::uint32_t)>(0x006A1580)(half_size, params);
        cursor = current_block;
        block_size = half_size;
        limit = current_block + half_size;
        pending_flag = 0u;
    }

    void frame_pool::free_buffers()
    {
        // 0x00557FF0 (ev_bc706bfa...): 0x00732840 is an empty function.
        call_function<void(__cdecl*)()>(0x00732840)();
        const auto old_current = current_block;
        buffer_size = 0u;
        call_function<void(__cdecl*)(void*)>(0x006A1590)(reinterpret_cast<void*>(old_current));
        call_function<void(__cdecl*)(void*)>(0x006A1590)(reinterpret_cast<void*>(next_block));
        current_block = 0u;
        next_block = 0u;
        block_size = 0u;
        cursor = 0u;
        limit = 0u;
        pending_flag = 0u;
    }

    void frame_pool::reset_buffers()
    {
        // 0x00558040 (ev_d3b58f89...): swaps the two buffers, records the used
        // bytes of the finished buffer and keeps counters in native signed order
        // where the assembly uses JLE.
        if (overflow_flag != 0u && missing_bytes > peak_missing_bytes)
        {
            peak_missing_bytes = missing_bytes;
        }

        const auto old_current = current_block;
        const auto old_next = next_block;
        const auto used = static_cast<std::uint32_t>(cursor - old_current);

        overflow_flag = 0u;
        missing_bytes = 0u;
        if (static_cast<std::int32_t>(used) > static_cast<std::int32_t>(peak_used))
        {
            peak_used = used;
        }

        const auto old_recent = recent_used;
        last_used = used;
        recent_used = used;
        limit = block_size + old_next;
        previous_used = old_recent;
        current_block = old_next;
        next_block = old_current;
        active_block = old_next;
        cursor = old_next;
        pending_flag = 0u;
        ++reset_count;
    }

    auto frame_pool::current_buffer_size() -> alloc_size_t
    {
        // 0x00557F80 (ev_145916ac...): MOV EAX,[0x00A8FF2C]; RET.
        return buffer_size;
    }

    auto frame_pool::malloc_matrix(std::uint32_t count) -> matrix4x4*
    {
        // 0x00402850 (ev_be12e78a...): align(count * 0x40, 0x10) in 32-bit
        // unsigned arithmetic; success requires cursor + size < limit (strict).
        const std::uint32_t size = ((count << 6) + 0xFu) & 0xFFFFFFF0u;
        const auto slot = cursor;
        const auto next = slot + size;
        if (next < limit)
        {
            cursor = next;
            return reinterpret_cast<matrix4x4*>(slot);
        }

        overflow_flag = 1u;
        missing_bytes += size;
        return nullptr;
    }
}
