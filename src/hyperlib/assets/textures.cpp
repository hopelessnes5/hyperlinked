#include <hyperlib/options.hpp>
#include <hyperlib/utils/utils.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/assets/textures.hpp>
#include <hyperlib/renderer/directx.hpp>

#define CHECK_BARRIER_STRINGS

namespace hyper
{
    void texture::render_state::initialize(texture::info* texture)
    {
        *reinterpret_cast<std::uint32_t*>(this) = 0u; // hard reset (idk why blackbox doesn't do it btw)

        std::uint32_t class_key = texture->class_key;

        if (class_key != 0xC509D75Cu && class_key != 0x754F4DE0u) // idk what those are
        {
            this->sub_sort_key = true;
        }

        this->alpha_test_enabled = texture->usage_type == texture::alpha_usage_type::punchthru;

        if (texture->blend_type > texture::alpha_blend_type::src_copy)
        {
            this->alpha_blend_enabled = true;

            switch (texture->blend_type)
            {
                case texture::alpha_blend_type::blend:
                    this->alpha_blend_src = ::D3DBLEND_SRCALPHA;
                    this->alpha_blend_dest = ::D3DBLEND_INVSRCALPHA;
                    break;
                
                case texture::alpha_blend_type::additive:
                    this->alpha_blend_src = ::D3DBLEND_SRCALPHA;
                    this->alpha_blend_dest = ::D3DBLEND_ONE;
                    this->is_additive_blend = true;
                    this->colour_write_alpha = true;
                    break;
                
                case texture::alpha_blend_type::subtractive:
                    this->alpha_blend_src = ::D3DBLEND_ZERO;
                    this->alpha_blend_dest = ::D3DBLEND_INVSRCCOLOR;
                    break;
                
                case texture::alpha_blend_type::overbright:
                    this->alpha_blend_src = ::D3DBLEND_SRCALPHA;
                    this->alpha_blend_dest = ::D3DBLEND_INVSRCALPHA;
                    break;
                
                case texture::alpha_blend_type::dest_blend:
                    this->alpha_blend_src = ::D3DBLEND_DESTALPHA;
                    this->alpha_blend_dest = ::D3DBLEND_INVDESTALPHA;
                    break;
                
                case texture::alpha_blend_type::dest_additive:
                    this->alpha_blend_src = ::D3DBLEND_DESTALPHA;
                    this->alpha_blend_dest = ::D3DBLEND_ONE;
                    break;
            }
        }
        else
        {
            this->z_write_enabled = true;
            this->alpha_blend_src = ::D3DBLEND_ONE;
            this->alpha_blend_dest = ::D3DBLEND_ZERO;

            if (!this->alpha_test_enabled && (texture->flags & texture::bit_flags::disable_culling) != texture::bit_flags::disable_culling)
            {
                this->is_backface_culled = true;
            }
        }

        if ((texture->tilable_uv & texture::tileable_type::u_mirror) == texture::tileable_type::u_mirror)
        {
            this->texture_address_u = ::D3DTADDRESS_MIRROR;
        }
        else
        {
            this->texture_address_u = (texture->tilable_uv & texture::tileable_type::u_repeat) == texture::tileable_type::u_repeat 
                ? ::D3DTADDRESS_WRAP 
                : ::D3DTADDRESS_CLAMP;
        }

        if ((texture->tilable_uv & texture::tileable_type::v_mirror) == texture::tileable_type::v_mirror)
        {
            this->texture_address_v = ::D3DTADDRESS_MIRROR;
        }
        else
        {
            this->texture_address_v = (texture->tilable_uv & texture::tileable_type::v_repeat) == texture::tileable_type::v_repeat 
                ? ::D3DTADDRESS_WRAP 
                : ::D3DTADDRESS_CLAMP;
        }

        this->bias_level = texture->bias_level & 3;
        this->alpha_test_ref = 11u; // 0x0073B9E0

        if (class_key == hashing::bin_const("Tree Leaves") || class_key == hashing::bin_const("Tree Cards") || class_key == hashing::bin_const("MultiPass Blend"))
        {
            this->multi_pass_blend = true;
            texture->apply_alpha_sorting = 2;
        }

        bool is_barrier = class_key == hashing::bin_const("Barrier Mask")
#if defined(CHECK_BARRIER_STRINGS)
            || !::strncmp(reinterpret_cast<const char*>(texture->name), "SFX_TRACKBARRIER", 16u)
#endif
            ;

        if (is_barrier)
        {
            this->colour_write_alpha = false;
        }
        else
        {
            if (class_key == hashing::bin_const("Bloom Alpha Mask"))
            {
                this->colour_write_alpha = true;
            }
        }

        this->has_texture_animation = texture->scroll != texture::scroll_type::none;
    }

    texture::render_state::operator std::uint32_t()
    {
        return *reinterpret_cast<std::uint32_t*>(this);
    }

    namespace
    {
        // Native 0x0055CFD0 has two pack lookups selected by its third argument (include_unloaded).
        // Evidence: ev_06fd329cc68c7d464e19614b9108aebbea9aafb7d3dd2cc344d7665092dc6a6f
        // (0x55CFD0..0x55D0FE, 300 bytes, 102 instructions) and the helper dossiers in
        // rea-temp/race-type-2026-12-26.json.
        auto find_in_pack(texture::pack* source, std::uint32_t key, bool include_unloaded) -> texture::info*
        {
            if (!include_unloaded)
            {
                // include_unloaded == 0 calls 0x0055CBF0(pack, key) (__thiscall, RET 4) for each pack.
                // That helper rechecks the loaded bucket 0x00A921B4[key & 0x1FFF], requires the pack
                // header index table, searches it through 0x00558360 and accepts only a texture with
                // non-null image_data and, when palette_size != 0, non-null weights.
                using loaded_lookup = texture::info*(__thiscall*)(texture::pack*, std::uint32_t);
                return call_function<loaded_lookup>(0x0055CBF0)(source, key);
            }

            // include_unloaded != 0 searches the pack index directly through 0x00558360 and takes
            // entry->texture without the image_data/palette/weights checks.
            const auto* header = source->header;
            if (header == nullptr || header->texture_index_entry_table == nullptr)
            {
                return nullptr;
            }
            using search = texture::index_entry*(__cdecl*)(std::uint32_t, texture::index_entry*,
                std::uint32_t, std::uint32_t, std::uint32_t);
            const auto* entry = call_function<search>(0x00558360)(key, header->texture_index_entry_table,
                source->textures_count, 0, sizeof(texture::index_entry));
            return entry != nullptr ? entry->texture : nullptr;
        }
    }

    auto texture::get_texture_info(std::uint32_t key, bool default_if_not_found, bool include_unloaded) -> texture::info*
    {
        // 0x0055CFD0 checks the direct cache before testing pack residency. A cache hit is returned
        // as is, even for include_unloaded == false; nothing is written back on that path.
        auto* const cache = reinterpret_cast<info**>(0x00A8F208);
        auto* const cached_keys = reinterpret_cast<std::uint32_t*>(0x00A8F608);
        auto& packs = *reinterpret_cast<linked_list<pack>*>(0x00A90084);
        if (key != 0)
        {
            auto* cached = cache[key & 0xFFu];
            if (cached && cached->key == key)
            {
                return cached;
            }

            if (!packs.empty() && loaded_table.is_loaded(key))
            {
                for (auto* current = packs.begin(); current != packs.end(); current = current->next())
                {
                    if (auto* found = find_in_pack(current, key, include_unloaded))
                    {
                        // Native unlinks the pack node and reinserts it at the front of the list
                        // before caching the found texture under its own key & 0xFF.
                        packs.move_front(current);
                        const auto slot = found->key & 0xFFu;
                        found->used_flag = 1;
                        cache[slot] = found;
                        cached_keys[slot] = found->key;
                        return found;
                    }
                }
            }

            using lookup = info*(__cdecl*)(std::uint32_t);
            if (auto* alternate = call_function<lookup>(0x00732860)(key))
            {
                return alternate;
            }
            const auto count = *reinterpret_cast<const std::uint32_t*>(0x00A8FF5C);
            const auto* keys = reinterpret_cast<const std::uint32_t*>(0x00A8FA08);
            auto* const entries = reinterpret_cast<info**>(0x00A8FAA8);
            for (std::uint32_t i = 0; i < count; ++i)
            {
                if (keys[i] == key)
                {
                    if (entries[i])
                    {
                        return entries[i];
                    }
                    break;
                }
            }
        }

        // Native, when default_if_not_found is nonzero and 0x00A8FFB0 is still null, executes
        // `MOV [0x00000000], EAX` (0x55D0F3) and then returns 0. The project assumes a default was
        // installed and returns nullptr instead of writing through null: a deliberate divergence.
        return default_if_not_found ? default_texture : nullptr;
    }

    auto texture::get_texture_page_range(std::uint32_t key, std::int32_t bucket) -> texture::page_range*
    {
        return call_function<texture::page_range*(__cdecl*)(std::uint32_t, std::int32_t)>(0x0055A100)(key, bucket);
    }

    void texture::set_e_texture_key(e_texture& texture, std::uint32_t texture_key)
    {
        if (texture.key == texture_key)
        {
            return;
        }
        if (texture.key)
        {
            texture.disconnect();
        }
        texture.key = texture_key;
        if (!texture_key)
        {
            texture.texture = nullptr;
            return;
        }

        texture.texture = get_texture_info(texture_key, false, false);
        auto& pending = *reinterpret_cast<linked_list<e_texture>*>(0x00A941FC);
        auto& bindings = texture.texture ? texture.texture->pack->e_texture_list : pending;
        bindings.add(&texture);
    }

    auto texture::get_scroll_s(const texture::info& info, float delta_time) -> float
    {
        return texture::get_scroll(delta_time, info.scroll_speed_s * 0.00024414062f, info.scroll, info.scroll_time_step * 0.00390625f);
    }

    auto texture::get_scroll_t(const texture::info& info, float delta_time) -> float
    {
        return texture::get_scroll(delta_time, info.scroll_speed_t * 0.00024414062f, info.scroll, info.scroll_time_step * 0.00390625f);
    }

    auto texture::get_scroll(float delta_time, float speed, scroll_type scroll, float step) -> float
    {
        if (scroll == scroll_type::none)
        {
            return 0.0f;
        }

        if (scroll == scroll_type::snap)
        {
            delta_time = static_cast<float>(static_cast<std::int32_t>(delta_time / step));
        }

        return delta_time * speed - static_cast<std::int32_t>(delta_time * speed);
    }

    void texture::update_animations()
    {
        BENCHMARK();

        if (options::texture_animations_enabled)
        {
            float real_time = utils::get_real_time();
            float world_time = game_flow::manager::instance.current_state == game_flow::state::in_frontend
                ? real_time
                : utils::get_world_time();

            for (animation* i = animation::list.begin(); i != animation::list.end(); i = i->next())
            {
                if (i->valid)
                {
                    float time = i->base == animation::time_base::world ? world_time : real_time;

                    std::uint8_t count = i->frame_count;

                    std::uint8_t base_frame = static_cast<std::uint8_t>(static_cast<std::int32_t>(i->fps * time) % count);

                    if (base_frame != i->current_frame)
                    {
                        i->current_frame = base_frame;

                        for (std::uint8_t k = 0u; k < count; ++k)
                        {
                            i->table[k].texture->pinfo->texture = i->table[(base_frame + k) % count].data->attached;
                        }
                    }
                }
            }
        }
    }
}
