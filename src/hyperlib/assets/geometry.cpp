#include <hyperlib/utils/utils.hpp>
#include <hyperlib/assets/geometry.hpp>
#include <hyperlib/renderer/directx.hpp>
#include <hyperlib/renderer/effect.hpp>
#include <cstddef>

namespace hyper
{
    namespace
    {
        struct replacement_texture_registration
        {
            geometry::replacement_texture_entry* entries;
            std::int16_t count;
            std::uint16_t references;
        };

        ASSERT_SIZE(replacement_texture_registration, 8);
        static_assert(offsetof(replacement_texture_registration, count) == 4);
        static_assert(offsetof(replacement_texture_registration, references) == 6);

        void release_replacement_textures(geometry::replacement_texture_entry* entries)
        {
            auto& registrations = *reinterpret_cast<replacement_texture_registration(*)[182]>(0x00A8EC30);
            auto& active_count = *reinterpret_cast<std::uint32_t*>(0x00A8FF6C);

            for (auto& registration : registrations)
            {
                if (registration.entries == entries)
                {
                    --registration.references;

                    if (registration.references == 0u)
                    {
                        registration.entries = nullptr;
                        --active_count;
                    }

                    return;
                }
            }
        }
    }

    geometry::model::model() : key(0u), solid(nullptr), replacement_textures(nullptr), replacement_texture_count(0u), lod_level(-1)
    {
    }

    geometry::model::model(std::uint32_t key) : solid(nullptr)
    {
        this->init(key);
    }

    geometry::model::~model()
    {
        this->uninit();
    }

    void geometry::model::init(std::uint32_t hash_key)
    {
        this->key = hash_key;
        this->replacement_textures = nullptr;
        this->replacement_texture_count = 0u;
        this->lod_level = -1;

        if (hash_key != 0u)
        {
            geometry::solid* found = geometry::find_solid(hash_key);

            if (found == nullptr)
            {
                model::unattached_list.add(this);
            }
            else
            {
                this->connect(found);
            }
        }
    }

    void geometry::model::uninit()
    {
        this->release_bindings();
        this->lod_level = -1;
    }

    // 0x0055BF70 leaves the LOD and the slot itself to the owner.
    void geometry::model::release_bindings()
    {
        if (this->key != 0u || this->solid != nullptr)
        {
            this->disconnect();
        }

        this->solid = nullptr;
        this->key = 0u;

        if (this->replacement_textures != nullptr)
        {
            release_replacement_textures(this->replacement_textures);
        }

        this->replacement_textures = nullptr;
        this->replacement_texture_count = 0u;
    }

    void geometry::model::connect(geometry::solid* solid_to_connect)
    {
        if (this->key != 0u && solid_to_connect != this->solid)
        {
            this->disconnect();

            if (solid_to_connect == nullptr)
            {
                model::unattached_list.add(this);
            }
            else
            {
                solid_to_connect->model_list.add(this);
            }

            this->solid = solid_to_connect;
        }
    }

    auto geometry::model::next_position_marker(const position_marker* current) const -> position_marker*
    {
        if (!solid || !solid->position_markers || !solid->position_marker_count)
        {
            return nullptr;
        }
        auto* first = solid->position_markers;
        if (!current)
        {
            return first;
        }

        // 0x0055C0F0 sign-extends the count, then compares unsigned x86 addresses.
        // A non-null cursor need not be aligned to a marker boundary.
        const auto count = static_cast<std::int8_t>(solid->position_marker_count);
        const auto begin = reinterpret_cast<std::uintptr_t>(first);
        const auto last = begin + (count - 1) * sizeof(position_marker);
        const auto cursor = reinterpret_cast<std::uintptr_t>(current);
        if (cursor < begin || cursor >= last)
        {
            return nullptr;
        }
        return reinterpret_cast<position_marker*>(cursor + sizeof(position_marker));
    }

    bool geometry::model::is_lit() const
    {
        if (this->solid != nullptr)
        {
            return (this->solid->flag & (solid::flags::is_lit | solid::flags::want_spotlight_context)) != 0;
        }

        return false;
    }

    bool geometry::model::get_bounding_box(vector3& bbox_min, vector3& bbox_max) const
    {
        if (this->solid == nullptr)
        {
            bbox_min = vector3::zero();
            bbox_max = vector3::zero();

            return false;
        }
        else
        {
            bbox_min = this->solid->bbox_min;
            bbox_max = this->solid->bbox_max;

            return true;
        }
    }

    void geometry::model::apply_replacement_texture_table(geometry::replacement_texture_handle* handle, bool fixup)
    {
        if (this->replacement_textures != nullptr && this->replacement_texture_count != 0u)
        {
            if (fixup)
            {
                for (std::uint16_t i = 0u; i < this->replacement_texture_count; ++i)
                {
                    replacement_texture_entry& entry = this->replacement_textures[i];

                    if (entry.texture == nullptr || reinterpret_cast<intptr_t>(entry.texture) == -1 || entry.texture->key != entry.new_key)
                    {
                        entry.texture = texture::get_texture_info(entry.new_key, true, false);
                    }
                }
            }

            texture_entry* entries = this->solid->textures;

            std::uint32_t entry_count = this->solid->texture_count;

            for (std::uint32_t i = 0u; i < entry_count; ++i)
            {
                texture_entry& current = entries[i];

                for (std::uint32_t k = 0u; k < this->replacement_texture_count; ++k)
                {
                    replacement_texture_entry& entry = this->replacement_textures[k];

                    if (entry.new_key != 0u && current.key == entry.old_key)
                    {
                        handle->entry = &current;
                        handle->original = current.texture_info;

                        current.texture_info = entry.texture;

                        handle++;

                        break;
                    }
                }
            }
        }

        handle->entry = nullptr;
        handle->original = nullptr;
    }

    void geometry::model::restore_replacement_texture_table(geometry::replacement_texture_handle* handle)
    {
        while (handle->entry != nullptr)
        {
            handle->entry->texture_info = handle->original;
            ++handle;
        }
    }

    void geometry::platform_info::create_vertex_buffers()
    {
        shader_type last_type = static_cast<shader_type>(-1);

        for (std::uint32_t i = 0u; i < this->submesh_count; ++i)
        {
            geometry::mesh_entry& entry = this->mesh_entry_table[i];

            if (entry.type == last_type)
            {
                entry.d3d_vertex_buffer = this->mesh_entry_table[i - 1].d3d_vertex_buffer;
                entry.d3d_vertex_count = this->mesh_entry_table[i - 1].d3d_vertex_count;
            }
            else
            {
                void* buffer;

                last_type = entry.type;

                directx::device()->CreateVertexBuffer(entry.file_vertex_buffer_size, D3DUSAGE_WRITEONLY, 0u, ::D3DPOOL_MANAGED, &entry.d3d_vertex_buffer, nullptr);

                entry.d3d_vertex_count = entry.file_vertex_buffer_size / entry.effect->stride();

                if (SUCCEEDED(entry.d3d_vertex_buffer->Lock(0u, 0u, &buffer, 0u)))
                {
                    ::memcpy(buffer, entry.file_vertex_buffer, entry.file_vertex_buffer_size);

                    entry.d3d_vertex_buffer->Unlock();
                }
            }
        }

        this->are_chunks_loaded = true;
    }

    auto geometry::find_solid(std::uint32_t key) -> geometry::solid*
    {
        return geometry::find_solid(key, nullptr);
    }

    auto geometry::find_solid(std::uint32_t key, geometry::list_header* header) -> geometry::solid*
    {
        if (!geometry::loaded_table.is_loaded(key))
        {
            return nullptr;
        }

        std::uint32_t time = utils::get_ticker();

        geometry::solid* result = nullptr;

        if (header == nullptr)
        {
            for (list_header* i = geometry::list_header::list.begin(); i != geometry::list_header::list.end(); i = i->next())
            {
                void* ptr = utils::scan_hash_table_key32(key, i->solid_index_entry_table, i->solid_count, offsetof(index_entry, key), sizeof(index_entry));

                index_entry* entry = reinterpret_cast<index_entry*>(ptr);

                if (entry != nullptr && entry->solid != nullptr)
                {
                    result = entry->solid;

                    geometry::list_header::list.move_front(i);

                    break;
                }
            }
        }
        else
        {
            void* ptr = utils::scan_hash_table_key32(key, header->solid_index_entry_table, header->solid_count, offsetof(index_entry, key), sizeof(index_entry));

            index_entry* entry = reinterpret_cast<index_entry*>(ptr);

            if (entry != nullptr)
            {
                result = entry->solid;
            }
        }

        geometry::total_find_time += utils::get_ticker_difference(time, utils::get_ticker());

        return result;
    }
}
