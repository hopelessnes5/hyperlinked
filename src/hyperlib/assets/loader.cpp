#include <hyperlib/global_vars.hpp>
#include <hyperlib/memory/memory.hpp>
#include <hyperlib/assets/loader.hpp>
#include <hyperlib/assets/textures.hpp>

namespace hyper
{
    namespace
    {
        // 0x006997A0 (ev_9170d2cb...): two arrays of (callback, param) dword pairs
        // with pre-increment counters; no bounds checks. The meaning of the byte
        // gate and of the two tables is not established by this body.
        auto& alternate_gate = *reinterpret_cast<const std::uint8_t*>(0x00A995E0);
        auto& alternate_count = *reinterpret_cast<std::uint32_t*>(0x00A995E4);
        auto* alternate_slots = reinterpret_cast<std::uint32_t*>(0x00A992D8);
        auto& default_count = *reinterpret_cast<std::uint32_t*>(0x00A995DC);
        auto* default_slots = reinterpret_cast<std::uint32_t*>(0x00A99358);
    }

    void loader::service_resource_loading()
    {
        call_function<void(__cdecl*)()>(0x006B68D0)();
    }

    void loader::set_delayed_resource_callback(void(*callback)(void*), void* param, std::uint8_t non_recursive)
    {
        // 0x006997A0 reads the low byte of the third argument and then the gate
        // [0x00A995E0] only when that byte is nonzero. The counter is incremented
        // before storing the pair; both slots use the old index computed before INC.
        const std::uint32_t entry_callback = reinterpret_cast<std::uint32_t>(callback);
        const std::uint32_t entry_param = reinterpret_cast<std::uint32_t>(param);

        if (non_recursive != 0u && alternate_gate != 0u)
        {
            const std::uint32_t index = alternate_count++;
            alternate_slots[index * 2u] = entry_callback;
            alternate_slots[index * 2u + 1u] = entry_param;
        }
        else
        {
            const std::uint32_t index = default_count++;
            default_slots[index * 2u] = entry_callback;
            default_slots[index * 2u + 1u] = entry_param;
        }
    }

    namespace
    {
        // 0x00699320 (ev_a417565e..., 0x699320..0x699371): dispatches one chunk.
        // The lookup object, the handler at +8 and the handler table remain native.
        using chunk_handler = std::int32_t(__cdecl*)(chunk*);

        auto call_chunk_loader(chunk* block) -> std::int32_t
        {
            const std::uint32_t id = *reinterpret_cast<const std::uint32_t*>(block);
            if (id == 0u)
            {
                return 1;
            }

            const std::uintptr_t lookup = reinterpret_cast<std::uintptr_t>(
                call_function<void*(__cdecl*)(std::uint32_t)>(0x0046D700)(id));
            if (lookup != 0u)
            {
                // Direct handler result is returned as-is (no normalization).
                const auto handler = *reinterpret_cast<const chunk_handler*>(lookup + 0x08u);
                return handler(block);
            }

            // Fallback table [0x00A62B78, 0x00A62BD4): first nonzero returns 1.
            for (std::uintptr_t slot = 0x00A62B78u; slot < 0x00A62BD4u; slot += 4u)
            {
                const auto handler = *reinterpret_cast<const chunk_handler*>(slot);
                if (handler(block) != 0)
                {
                    return 1;
                }
            }

            return 0;
        }
    }

    void loader::load_chunks(void* memory, size_t size, const char* debug_name)
    {
        call_function<void(__cdecl*)(void*, size_t, const char*)>(0x006AD870)(memory, size, debug_name);
        auto* block = reinterpret_cast<chunk*>(memory);
        const uintptr_t end = reinterpret_cast<uintptr_t>(block) + size;

        for (chunk* curr = block; reinterpret_cast<uintptr_t>(curr) < end; curr = curr->end())
        {
            call_function<std::uint32_t(__cdecl*)()>(0x0046CEC0)();
            if (call_chunk_loader(curr) == 0)
            {
                // 0x006AD922 faults after the handler has returned zero.
                // Re-entering 0x006AD8F0 would invoke the handler twice.
                HYPER_FAIL("Chunk loader rejected a block");
                return;
            }
        }

        if (*reinterpret_cast<volatile const std::uint8_t*>(0x00A995F8) == 0u)
        {
            call_function<std::uint32_t(__cdecl*)()>(0x0046CEC0)();
            call_function<void(__cdecl*)()>(0x00557F30)();
        }
    }

    void loader::unload_chunks(void* memory, size_t size)
    {
        call_function<void(__cdecl*)(void*, size_t)>(0x006A83A0)(memory, size);
    }

    void loader::verify_chunk_integrity(chunk* block, size_t size, std::uint32_t)
    {
        const uintptr_t begin = reinterpret_cast<uintptr_t>(block);
        const uintptr_t end = begin + size;
        if (begin == end)
        {
            return;
        }

        // 0x006AD870 walks only the outer sequence. It restarts once after
        // an out-of-range next address, then enters the native failure path.
        for (int pass = 0; pass < 2; ++pass)
        {
            uintptr_t current = begin;
            while (true)
            {
                const auto* curr = reinterpret_cast<const chunk*>(current);
                const uintptr_t next = current + sizeof(chunk) + curr->size();
                if (next == end)
                {
                    return;
                }
                if (next < begin || next > end)
                {
                    break;
                }
                current = next;
            }
        }

        // Loader detours are disabled. Calling the original here preserves
        // its fault, but repeats reads on malformed input.
        call_function<void(__cdecl*)(void*, size_t, const char*)>(0x006AD870)(block, size, nullptr);
    }

    auto loader::split_temp_perm_chunks(bool count_temp, chunk* block, size_t size, void* dst, size_t dst_offset, std::uint32_t depth) -> size_t
    {
        ++depth;
        if (static_cast<std::int32_t>(depth) > 10)
        {
            // 0x0069942E faults before inspecting the block.
            using split_fn = size_t(__cdecl*)(bool, chunk*, size_t, void*, size_t, std::uint32_t);
            return call_function<split_fn>(0x00699420)(count_temp, block, size, dst, dst_offset, depth - 1u);
        }

        const uintptr_t end = reinterpret_cast<uintptr_t>(block) + size;

        for (chunk* curr = block; reinterpret_cast<uintptr_t>(curr) < end; curr = curr->end())
        {
            const auto raw_split = *reinterpret_cast<volatile const std::uint32_t*>(0x00A62B74);
            const auto is_temp = curr->id() == block_id::texture_pack_vram ? static_cast<std::uint8_t>(raw_split) : 0u;

            if (is_temp == count_temp)
            {
                std::uint32_t diff = static_cast<std::uint32_t>((reinterpret_cast<uintptr_t>(curr) - dst_offset) & 0x7F);

                if (diff != 0u && diff <= 8u)
                {
                    diff += 0x80u;
                }

                if (dst != nullptr && diff != 0u)
                {
                    auto* header = reinterpret_cast<std::uint32_t*>(reinterpret_cast<uintptr_t>(dst) + dst_offset);
                    header[1] = diff - 8u;
                    header[0] = 0u;

                    ::memset(reinterpret_cast<char*>(dst) + dst_offset + sizeof(chunk), 0x11, diff - 8u);
                }

                dst_offset += diff;
            }

            if (!curr->is_container() || is_temp)
            {
                if (is_temp == count_temp)
                {
                    if (dst != nullptr)
                    {
                        // The EXE copies forward, including for overlapping ranges.
                        auto* target = reinterpret_cast<std::uint8_t*>(dst) + dst_offset;
                        const auto* source = reinterpret_cast<const std::uint8_t*>(curr);
                        const auto bytes = curr->size() + sizeof(chunk);
                        for (size_t i = 0; i < bytes / 4u; ++i)
                        {
                            std::uint32_t word;
                            ::memcpy(&word, source + i * 4u, sizeof(word));
                            ::memcpy(target + i * 4u, &word, sizeof(word));
                        }
                        for (size_t i = bytes & ~size_t(3u); i < bytes; ++i)
                        {
                            target[i] = source[i];
                        }
                    }

                    dst_offset += curr->size() + sizeof(chunk);
                }
            }
            else
            {
                size_t next_offset = loader::split_temp_perm_chunks(count_temp, reinterpret_cast<chunk*>(curr->data()), curr->size(), dst, dst_offset + sizeof(chunk), depth);

                if (next_offset != dst_offset + sizeof(chunk))
                {
                    if (dst != nullptr)
                    {
                        // 0x00699508 reads the source id after recursion.
                        // Publish it before the new size, even when the
                        // destination header overlaps the source header.
                        const auto id = static_cast<std::uint32_t>(curr->id());
                        auto* header = reinterpret_cast<volatile std::uint32_t*>(reinterpret_cast<uintptr_t>(dst) + dst_offset);
                        header[0] = id;
                        header[1] = static_cast<std::uint32_t>(next_offset - dst_offset - sizeof(chunk));
                    }

                    dst_offset = next_offset;
                }
            }
        }

        return dst_offset;
    }
    
    void loader::clobber_perm_chunks(chunk* block, size_t size)
    {
        const uintptr_t end = reinterpret_cast<uintptr_t>(block) + size;

        chunk* curr = block;

        while (reinterpret_cast<uintptr_t>(curr) < end)
        {
            const auto id = curr->id();
            const auto payload_size = curr->size();
            auto* next = reinterpret_cast<chunk*>(reinterpret_cast<uintptr_t>(curr) + sizeof(chunk) + payload_size);
            const auto split_flag = *reinterpret_cast<volatile const std::uint32_t*>(0x00A62B74);
            const bool is_temp = id == block_id::texture_pack_vram && static_cast<std::uint8_t>(split_flag) != 0u;

            if (!is_temp)
            {
                if ((static_cast<std::uint32_t>(id) & 0x80000000u) != 0u)
                {
                    loader::clobber_perm_chunks(reinterpret_cast<chunk*>(curr->data()), payload_size);

                    curr->set_size(0u);
                }

                curr->set_id(block_id::empty);
            }

            curr = next;
        }
    }

    bool loader::load_temp_perm_chunks(void** memory, size_t* size, std::uint32_t alloc_params, const char* debug_name)
    {
        // Both input fields are read before either zero check in 0x006ADBC0.
        chunk* block = reinterpret_cast<chunk*>(*memory);
        size_t count = *size;
        if (block == nullptr || count == 0u)
        {
            return false;
        }

        using prepare_fn = void(__cdecl*)(void*, size_t, const char*);
        using split_fn = size_t(__cdecl*)(bool, chunk*, size_t, void*, size_t, std::uint32_t);
        using clobber_fn = void(__cdecl*)(chunk*, size_t);
        const auto prepare = call_function<prepare_fn>(0x006AD870);
        const auto split = call_function<split_fn>(0x00699420);
        const auto load = call_function<prepare_fn>(0x006AD8F0);
        prepare(block, count, debug_name);
        const size_t perm_size = split(false, block, count, nullptr, 0u, 0u);
        if (split(true, block, count, nullptr, 0u, 0u))
        {
            void* perm_memory = hyper::memory::malloc(perm_size, alloc_params);
            split(false, block, count, perm_memory, 0u, 0u);
            call_function<clobber_fn>(0x00699570)(block, count);
            load(block, count, debug_name);
            load(perm_memory, perm_size, debug_name);
            call_function<prepare_fn>(0x006A83A0)(block, count, debug_name);
            hyper::memory::free(block);
            *size = perm_size;
            *memory = perm_memory;
            return true;
        }

        load(block, count, debug_name);
        return false;
    }

    void loader::post_load_fixup()
    {
        auto& disabled = *reinterpret_cast<volatile std::uint32_t*>(0x00A8FF94);
        auto& solids = *reinterpret_cast<volatile std::uint32_t*>(0x00A8FF98);
        auto& textures = *reinterpret_cast<volatile std::uint32_t*>(0x00A8FF9C);
        auto& animations = *reinterpret_cast<volatile std::uint32_t*>(0x00A8FFA0);
        if (disabled == 0u && (solids != 0u || textures != 0u))
        {
            loader::fixup_tables_plat();
            solids = 0u;
            textures = 0u;
            animations = 0u;
        }
    }

    void loader::fixup_tables_plat()
    {
        // 0x0070FB60 hashes each original string and looks it up before
        // publishing the corresponding pointer.
        using lookup_fn = texture::info*(__cdecl*)(std::uint32_t, std::uint32_t, std::uint32_t);
        const auto lookup = call_function<lookup_fn>(0x0055CFD0);
        const auto find = [lookup](uintptr_t address)
        {
            return lookup(hashing::bin(reinterpret_cast<const char*>(address)), 0u, 0u);
        };

        texture::rvm_texture = find(0x009E8888);
        texture::rvm_mask_texture = find(0x009E887C);
        texture::pip_mask_texture = find(0x009D72EC);
        texture::white_16x16_no_alpha_texture = find(0x009E8868);
        texture::info* ghost = find(0x009E81DC);

        for (size_t i = 0u; i < texture::ghost_car_textures.length(); ++i)
        {
            texture::ghost_car_textures[i] = ghost;
        }
    }
}
