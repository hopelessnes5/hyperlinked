#include <hyperlib/assets/flares.hpp>
#include <hyperlib/renderer/view.hpp>
#include <hyperlib/gameplay/dal.hpp>
#include <hyperlib/gameplay/g_race.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/streamer/parameter_map.hpp>
#include <hyperlib/renderer/directx.hpp>
#include <hyperlib/renderer/targets.hpp>
#include <hyperlib/renderer/world_renderer.hpp>

namespace hyper
{
    bool world_renderer::read_queued_material(std::uint32_t index, queued_material& result)
    {
        result = {};
        if (index >= rendering_model_count_ || index >= rendering_models_.length())
        {
            return false;
        }

        const auto& model = rendering_models_[index];
        if (!model.effect || (!model.is_tri_stripped && (!model.solid || !model.mesh.entry)))
        {
            return false;
        }

        const auto describe = [](const texture::info* info, const ::IDirect3DTexture9* resource)
        {
            queued_material::texture_slot slot{};
            slot.has_d3d_texture = resource != nullptr;
            if (info)
            {
                slot.has_info = true;
                slot.key = info->key;
                slot.class_key = info->class_key;
                slot.width = info->width;
                slot.height = info->height;
                slot.compression = info->image_compression_type;
                slot.alpha_usage = info->usage_type;
                slot.blend = info->blend_type;
                slot.scroll = info->scroll;
            }
            return slot;
        };

        result.shader = model.effect->id();
        result.flags = model.flags;
        result.state = model.render_bits;
        result.is_strip = model.is_tri_stripped;
        result.use_low_lod = model.use_low_lod;
        if (model.light_material)
        {
            result.has_light_material = true;
            result.light_material_key = model.light_material->key;
            result.lighting = model.light_material->material;
        }

        // The solid's replacement table may already have been restored by view::instance.
        result.diffuse = describe(model.diffuse_texture_info, model.d3d9_diffuse_texture);
        if (!model.is_tri_stripped)
        {
            result.solid_key = model.solid->key;
            result.material_key = model.mesh.entry->material_key;
            result.index_start = model.mesh.entry->index_start;
            result.triangle_count = model.mesh.entry->triangle_count;
            result.normal = describe(model.normal_texture_info, model.d3d9_normal_texture);
            result.height = describe(model.height_texture_info, model.d3d9_height_texture);
            result.specular = describe(model.specular_texture_info, model.d3d9_specular_texture);
            result.opacity = describe(model.opacity_texture_info, model.d3d9_opacity_texture);
        }
        return true;
    }

    void world_renderer::render_internal()
    {
        BENCHMARK();

        std::uint32_t count = world_renderer::rendering_model_count_;

        effect* effect = nullptr;

        std::int32_t use_low_lod = -1;

        for (std::uint32_t i = 0u; i < count; ++i)
        {
            rendering_model& model = world_renderer::rendering_models_[world_renderer::rendering_orders_[i].model_index];

            if (effect != model.effect || use_low_lod != static_cast<std::int32_t>(model.use_low_lod))
            {
                if (effect != nullptr)
                {
                    effect->finalize();
                }

                model.effect->set_current_pass(0u, nullptr, model.use_low_lod);

                use_low_lod = static_cast<std::int32_t>(model.use_low_lod);

                effect = model.effect;

                world_renderer::total_pass_swaps_++;
            }

            ASSERT(effect != nullptr);

            const render_view& view = render_view::views[render_target::current->view_id];

            effect->set_transforms(*model.local_to_world, view, model.base_texture_info->bias_level != 0u);

            world_renderer::total_transforms_set_++;

            if (model.local_to_world == &matrix4x4::identity())
            {
                world_renderer::total_identity_matrices_encountered_++;
            }

            if (model.light_context != nullptr)
            {
                effect->set_light_context(*model.light_context, *model.local_to_world);

                if (model.light_context->type == 0)
                {
                    effect->set_matrix(effect::parameter_type::cmLocalPositionMatrix, *model.local_to_world);
                }
            }

            if (model.light_material != nullptr)
            {
                effect->handle_material_data(*model.light_material, model.flags);
            }

            if (model.blend_data != nullptr)
            {
                effect->set_pca_blend_data(*model.blend_data);
            }

            if (model.is_tri_stripped)
            {
                const strip& strip = *model.mesh.strip;

                effect->set_texture_page(*model.diffuse_texture_info);

                directx::device()->SetRenderState(::D3DRS_ZWRITEENABLE, 0u);

                world_renderer::currently_set_vertex_buffer_ = nullptr;

                effect->commit_changes();

                for (std::uint32_t k = 0u; k < effect->pass_count(); ++k)
                {
                    directx::device()->DrawPrimitiveUP(::D3DPT_TRIANGLESTRIP, strip.vertex_count - 2u, strip.vertices, sizeof(strip::vertex));
                }

                directx::device()->SetRenderState(::D3DRS_ZWRITEENABLE, 1u);

                world_renderer::total_strips_drawn_++;

                strip::pool->free(model.mesh.strip);
            }
            else
            {
                geometry::platform_info* info = model.solid->pinfo;

                const geometry::mesh_entry& entry = *model.mesh.entry;

                effect->set_texture_maps(model, model.flags);

                if (model.blending_matrices != nullptr)
                {
                    effect->set_blend_matrices(model.blending_matrices, entry);
                }

                if (entry.d3d_vertex_buffer == nullptr && entry.vertex_count != 0u)
                {
                    if (world_renderer::vertex_buffers_created_this_frame_ >= 3 || info->d3d_index_buffer == nullptr)
                    {
                        continue;
                    }

                    info->create_vertex_buffers();

                    world_renderer::vertex_buffers_created_this_frame_++;
                }

                if (entry.d3d_vertex_buffer != nullptr)
                {
                    directx::device()->SetStreamSource(0u, entry.d3d_vertex_buffer, 0u, effect->stride());

                    world_renderer::currently_set_vertex_buffer_ = entry.d3d_vertex_buffer;
                    world_renderer::total_vertex_buffer_swaps_++;
                }

                if (info->d3d_index_buffer != world_renderer::currently_set_index_buffer_)
                {
                    world_renderer::total_index_buffer_swaps_++;

                    world_renderer::currently_set_index_buffer_ = info->d3d_index_buffer;

                    directx::device()->SetIndices(info->d3d_index_buffer);
                }

                if (info->polygon_count != 0u && entry.vertex_count < std::numeric_limits<std::uint16_t>::max())
                {
                    if (entry.triangle_count != 0u && info->d3d_index_buffer != nullptr)
                    {
                        effect->commit_and_draw_indexed(entry.d3d_vertex_count, entry.index_start, entry.triangle_count, model);
                    }
                }
            }
        }

        if (effect != nullptr)
        {
            effect->finalize();
        }

        world_renderer::currently_set_index_buffer_ = nullptr;
        world_renderer::currently_set_vertex_buffer_ = nullptr;
        world_renderer::rendering_model_count_ = 0u;
        world_renderer::some_value_00AB0BEC = 0u;
    }

    void world_renderer::draw_indexed_primitive(effect& effect, const rendering_model& model, const render_view& view)
    {
        const geometry::mesh_entry& entry = *model.mesh.entry;

        if (entry.vertex_count != 0u && entry.d3d_vertex_buffer != nullptr)
        {
            if (model.local_to_world == nullptr)
            {
                effect.set_matrix(effect::parameter_type::WorldViewProj, view.view_projection_matrix);
            }
            else
            {
                matrix4x4 world_view_proj;

                math::multiply_matrix(*model.local_to_world, view.view_projection_matrix, world_view_proj);

                effect.set_matrix(effect::parameter_type::WorldViewProj, world_view_proj);
            }

            directx::device()->SetStreamSource(0u, entry.d3d_vertex_buffer, 0u, model.effect->stride());

            directx::device()->SetVertexDeclaration(model.effect->get_vertex_declaration());

            directx::device()->SetIndices(model.solid->pinfo->d3d_index_buffer);

            effect.commit_changes();

            directx::device()->DrawIndexedPrimitive(::D3DPT_TRIANGLELIST, 0u, 0u, entry.d3d_vertex_count, entry.index_start, entry.triangle_count);
        }
    }

    void world_renderer::create_rendering_model(geometry::mesh_entry& entry, geometry::solid* solid, draw_flags flags, hyper::effect* effect, texture::info** textures, const matrix4x4* trs, const light::context::dynamic* context, const light_material::instance* material, const matrix4x4* blend_trs, pca::blend_data* pca)
    {
        BENCHMARK();

        if (world_renderer::rendering_model_count_ < world_renderer::rendering_models_.length())
        {
            rendering_model& model = world_renderer::rendering_models_[world_renderer::rendering_model_count_];

            model.base_texture_info = textures[0];
            model.render_bits = textures[0]->pinfo->state;
            model.d3d9_diffuse_texture = textures[0]->pinfo->texture;
            model.d3d9_normal_texture = textures[1]->pinfo->texture;
            model.d3d9_height_texture = textures[2]->pinfo->texture;
            model.d3d9_specular_texture = textures[3]->pinfo->texture;
            model.d3d9_opacity_texture = textures[4]->pinfo->texture;
            model.render_bits.wants_auxiliary_textures = true;
            model.light_context = context;
            model.light_material = material;
            model.solid = solid;
            model.mesh.entry = &entry;
            model.blending_matrices = blend_trs;
            model.local_to_world = trs;
            // The original clears the full four-byte slot at +0x20.
            ::memset(&model.is_tri_stripped, 0, sizeof(std::uint32_t));
            model.flags = flags;
            model.effect = effect;
            model.null = nullptr;
            model.negative_one = -1.0f;
            model.blend_data = pca;
            model.use_low_lod = effect->has_low_lod_technique() && (flags & draw_flags::use_low_lod) != 0u;
            model.diffuse_texture_info = textures[0];
            model.normal_texture_info = textures[1];
            model.height_texture_info = textures[2];
            model.specular_texture_info = textures[3];
            model.opacity_texture_info = textures[4];

            world_renderer::compute_sort_key(model);

            rendering_order& order = world_renderer::rendering_orders_[world_renderer::rendering_model_count_];

            order.model_index = world_renderer::rendering_model_count_;
            order.sort_flags = model.sort_flags;
            if (world_renderer::some_value_00A65240 == -1)
            {
                world_renderer::some_value_00A65240 = 0;
                world_renderer::some_value_00AB0BE8 = 1u;
            }
            else
            {
                ++world_renderer::some_value_00AB0BE8;
            }
            world_renderer::some_value_00AB0BEC += entry.index_count;
            ++world_renderer::rendering_model_count_;
        }
    }

    void world_renderer::create_rendering_strip(strip& strip, draw_flags flags, effect* effect, texture::info* texture, const matrix4x4* trs, const light::context::dynamic* context, const light_material::instance* material)
    {
        BENCHMARK();

        if (world_renderer::rendering_model_count_ < world_renderer::rendering_models_.length())
        {
            rendering_model& model = world_renderer::rendering_models_[world_renderer::rendering_model_count_];

            model.base_texture_info = texture;
            model.render_bits = texture->pinfo->state;
            model.d3d9_diffuse_texture = texture->pinfo->texture;
            model.d3d9_normal_texture = texture->pinfo->texture;
            model.d3d9_height_texture = texture->pinfo->texture;
            model.d3d9_specular_texture = texture->pinfo->texture;
            model.d3d9_opacity_texture = texture->pinfo->texture;
            model.render_bits.wants_auxiliary_textures = true;
            model.light_context = context;
            model.light_material = material;
            model.solid = nullptr;
            model.mesh.strip = &strip;
            model.blending_matrices = nullptr;
            model.local_to_world = trs;
            const std::uint32_t strip_flag = 1u;
            ::memcpy(&model.is_tri_stripped, &strip_flag, sizeof(strip_flag));
            model.flags = flags;
            model.effect = effect;
            model.null = nullptr;
            model.negative_one = -1.0f;
            model.blend_data = nullptr;
            model.use_low_lod = effect->has_low_lod_technique() && (flags & draw_flags::use_low_lod) != 0u;
            model.diffuse_texture_info = texture;
            model.normal_texture_info = texture;
            model.height_texture_info = texture;
            model.specular_texture_info = texture;
            model.opacity_texture_info = texture;

            world_renderer::compute_sort_key(model);

            rendering_order& order = world_renderer::rendering_orders_[world_renderer::rendering_model_count_];

            order.model_index = world_renderer::rendering_model_count_;
            order.sort_flags = model.sort_flags;
            world_renderer::some_value_00AB0BEC += strip.vertex_count;
            ++world_renderer::rendering_model_count_;
        }
    }

    void world_renderer::compute_sort_key(rendering_model& model)
    {
        if (model.is_tri_stripped)
        {
            model.sort_flags = 0u;
        }
        else
        {
            constexpr std::int32_t super_sort_flag = std::numeric_limits<std::int32_t>::min();

            const geometry::mesh_entry* entry = model.mesh.entry;

            if (model.base_texture_info->apply_alpha_sorting != 0u)
            {
                // 0x00714820 returns a converted integer depth in EAX.
                using depth_fn = std::int32_t(__cdecl*)(std::uint32_t, const geometry::mesh_entry*, const matrix4x4*);
                const auto depth = call_function<depth_fn>(0x00714820)(0u, entry, model.local_to_world);
                model.sort_flags = depth | super_sort_flag;
            }
            else
            {
                std::uint8_t rendering_order = model.base_texture_info->rendering_order;

                if (rendering_order == 0u)
                {
                    std::int32_t flags = static_cast<std::int32_t>((static_cast<std::uint32_t>(model.flags) ^ entry->material_key)) & 0xFFFFFF;

                    flags |= model.render_bits.sub_sort_key << 24;

                    flags |= static_cast<std::uint32_t>(model.use_low_lod) << 25;

                    model.sort_flags = flags | ((static_cast<std::uint32_t>(model.effect->id()) & 0x1Fu) << 26);
                }
                else
                {
                    // 0x00727A72 sign-extends the order byte before setting bit 31.
                    model.sort_flags = static_cast<std::int32_t>(static_cast<std::int8_t>(rendering_order)) | super_sort_flag;
                }
            }
        }
    }

    void world_renderer::reset()
    {
        world_renderer::currently_set_index_buffer_ = nullptr;
        world_renderer::currently_set_vertex_buffer_ = nullptr;
    }

    void world_renderer::render()
    {
        BENCHMARK();

        if (world_renderer::rendering_model_count_ == 0u)
        {
            world_renderer::some_value_00AB0BE8 = 0u;
        }
        else
        {
            // 0x0072C9D3 uses the game's own sorter. Its partitioning and
            // tie handling are observable in the order of submitted models.
            using sort_fn = void(__cdecl*)(rendering_order*, rendering_order*, std::int32_t);
            auto* begin = world_renderer::rendering_orders_;
            auto* end = begin + world_renderer::rendering_model_count_;
            call_function<sort_fn>(0x0072BC30)(begin, end, static_cast<std::int32_t>(world_renderer::rendering_model_count_));

            world_renderer::render_internal();

            world_renderer::some_value_00A65240 = -1;
        }
    }

    void world_renderer::depth_prepass()
    {
        if (effect_world_depth::instance == nullptr)
        {
            return;
        }

        std::uint32_t count = world_renderer::rendering_model_count_;

        if (count == 0u)
        {
            return;
        }

        BENCHMARK();

        const render_view& view = render_view::views[render_target::current->view_id];

        effect_world_depth& effect = *effect_world_depth::instance;

        directx::device()->SetRenderState(::D3DRS_ALPHAFUNC, ::D3DCMP_GREATEREQUAL);

        effect.set_current_pass(0u, "skinned", false);

        for (std::uint32_t i = 0u; i < count; ++i)
        {
            rendering_model& model = world_renderer::rendering_models_[world_renderer::rendering_orders_[i].model_index];

            if (!model.is_tri_stripped && model.blending_matrices != nullptr)
            {
                effect.set_blend_matrices(model.blending_matrices, *model.mesh.entry);

                world_renderer::draw_indexed_primitive(effect, model, view);
            }
        }

        effect.finalize();

        effect.set_current_pass(0u, "world", false);

        for (std::uint32_t i = 0u; i < count; ++i)
        {
            rendering_model& model = world_renderer::rendering_models_[world_renderer::rendering_orders_[i].model_index];

            if (model.is_tri_stripped || model.blending_matrices != nullptr)
            {
                if (model.is_tri_stripped)
                {
                    strip::pool->free(model.mesh.strip);
                }
            }
            else
            {
                if (model.render_bits.z_write_enabled)
                {
                    effect.set_texture(effect::parameter_type::DIFFUSEMAP_TEXTURE, model.d3d9_diffuse_texture);

                    if (model.render_bits.multi_pass_blend)
                    {
                        directx::device()->SetRenderState(::D3DRS_ALPHATESTENABLE, true);

                        directx::device()->SetRenderState(::D3DRS_ALPHAREF, model.render_bits.alpha_test_ref << 4);
                    }
                    else
                    {
                        directx::device()->SetRenderState(::D3DRS_ALPHATESTENABLE, false);
                    }

                    world_renderer::draw_indexed_primitive(effect, model, view);
                }
            }
        }

        effect.finalize();

        world_renderer::rendering_model_count_ = 0u;
        world_renderer::some_value_00AB0BEC = 0u;
    }
}
