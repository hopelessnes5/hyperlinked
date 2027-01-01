#include <hyperlib/assets/track.hpp>
#include <hyperlib/memory/frame_pool.hpp>
#include <hyperlib/renderer/directx.hpp>
#include <hyperlib/renderer/view.hpp>
#include <hyperlib/renderer/camera.hpp>
#include <hyperlib/renderer/targets.hpp>
#include <hyperlib/renderer/effect.hpp>
#include <hyperlib/renderer/light_renderer.hpp>
#include <hyperlib/renderer/rain_renderer.hpp>
#include <hyperlib/renderer/world_renderer.hpp>
#include <hyperlib/renderer/renderer.hpp>
#include <hyperlib/gameplay/game_flow.hpp>
#include <hyperlib/ui/feng_hud.hpp>

namespace hyper
{
	array<view::platform_info, static_cast<size_t>(view_id::count)> view::platform_info::infos(0x00B1A780);

	array<view::instance, static_cast<size_t>(view_id::count)> view::instance::views(0x00B4AF10);

	auto view::platform_interface::get_visible_state_sb(const bounds& bounds) const -> visible_state
	{
		BENCHMARK();

		std::uint32_t lod_increment = 1;

		const clipping_planes& clipping = this->pinfo->clipping_planes;

		for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(clipping_plane_type::count); ++i)
		{
			const plane& plane = clipping.planes[i];

			float ext_dot =
				::fabs(plane.normal.x) * bounds.extent.x +
				::fabs(plane.normal.y) * bounds.extent.y +
				::fabs(plane.normal.z) * bounds.extent.z;

			float cen_dot =
				plane.normal.x * bounds.center.x +
				plane.normal.y * bounds.center.y +
				plane.normal.z * bounds.center.z +
				plane.distance;

			if (cen_dot + ext_dot < 0.0f)
			{
				return visible_state::outside;
			}

			if (cen_dot - ext_dot < 0.0f)
			{
				lod_increment = 0u;
			}
		}

		return static_cast<visible_state>(lod_increment + 1u);
	}

	auto view::platform_interface::get_visible_state_sb(const vector3& point, const matrix4x4* trs) const -> visible_state
	{
		BENCHMARK();

		vector3 local(point);

		if (trs != nullptr)
		{
			math::transform_point(*trs, local);
		}

		const clipping_planes& clipping = this->pinfo->clipping_planes;

		for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(clipping_plane_type::count); ++i)
		{
			const plane& plane = clipping.planes[i];

			float dot =
				plane.normal.x * local.x +
				plane.normal.y * local.y +
				plane.normal.z * local.z +
				plane.distance;

			if (dot <= 0.0f)
			{
				return visible_state::outside;
			}
		}

		return visible_state::inside;
	}

	auto view::platform_interface::get_visible_state_sb(const vector3& bbox_min, const vector3& bbox_max, const matrix4x4* trs) const -> visible_state
	{
		BENCHMARK();

		std::uint32_t lod_increment = 1;

		vector3 center(bbox_min);
		vector3 extent(bbox_max);

		if (trs != nullptr)
		{
			math::transform_bound(*trs, center, extent);
		}

		center = (center + extent) * 0.5f;
		extent = (extent - center);

		const clipping_planes& clipping = this->pinfo->clipping_planes;

		for (std::uint32_t i = 0; i < static_cast<std::uint32_t>(clipping_plane_type::count); ++i)
		{
			const plane& plane = clipping.planes[i];

			float ext_dot =
				::fabs(plane.normal.x) * extent.x +
				::fabs(plane.normal.y) * extent.y +
				::fabs(plane.normal.z) * extent.z;

			float cen_dot =
				plane.normal.x * center.x +
				plane.normal.y * center.y +
				plane.normal.z * center.z +
				plane.distance;

			if (cen_dot + ext_dot < 0.0f)
			{
				return visible_state::outside;
			}

			if (cen_dot - ext_dot < 0.0f)
			{
				lod_increment = 0u;
			}
		}

		return static_cast<visible_state>(lod_increment + 1u);
	}

	void view::platform_interface::get_screen_position(const vector3& world_pos, vector3& screen_pos) const
	{
		BENCHMARK();

		vector4 local(world_pos);

		math::transform_point(this->pinfo->view_projection_matrix, local);

		float inverse = 1.0f / local.w;

		screen_pos.x = (local.x * inverse + 1.0f) * directx::resolution_x * +0.5f;
		screen_pos.y = (local.y * inverse - 1.0f) * directx::resolution_y * -0.5f;
		screen_pos.z = (local.z * inverse);
	}

	auto view::platform_interface::shadow_map_cull(const vector3& bbox_min, const vector3& bbox_max) const -> visible_state
	{
		// Native 0x0071EF30. Shadow-map cull/visibility gate against global frustum object 0x00B1E998.
		// Evidence (REA/Ghidra): pseudo ev_67bf9939387a5f3c4dce520dae28510611c4d90be529e693c077b36b800a3de7,
		// asm ev_7f8c161af0cc5acb4b1da86519f23dfa8e0e528bd31d499c81345bf45d2c57cb.
		// Callees followed to establish their contracts: 0x00716060 ev_0db5fea1271906851ede7e503c2d07de0604b6a02a272f7023ae0eb2e27eda17,
		// 0x00714FD0 ev_e176bb644eae4ac2e110390a45304206a4affd19a03277e2cd8da409097d1f5f,
		// 0x00715F50 ev_1d92106a47887582a9dfb48cfddc02cbd25913d8368e9f10553b5da9cf895b08.
		BENCHMARK();

		// OBSERVED address-backed globals (no existing project name found).
		auto& g_shadow_map_cull_enabled = *reinterpret_cast<std::uint32_t*>(0x00A652D8); // gate flag; only observed xref in 0x71EF30
		auto& g_shadow_cull_direction = *reinterpret_cast<vector3*>(0x00B1D500); // scaled by -1.0f (0x009C2914) before 0x715F50
		auto& g_shadow_cull_visible_counter = *reinterpret_cast<std::uint32_t*>(0x00AB0C1C); // incremented on detailed-hit path; adjacent to renderer::shadow_map_trs (0x00AB0C18)

		if (g_shadow_map_cull_enabled == 0u)
		{
			return visible_state::partial;
		}

		struct shadow_bbox
		{
			vector3 min;
			vector3 max;
		};

		shadow_bbox bbox {};
		bbox.min = bbox_min;

		// OBSERVED: asm copies only bbox_max.x into all three max components (0x71EF5C..0x71EF78).
		// Preserved for behavior parity; whether y/z were intentionally ignored is unknown.
		bbox.max.x = bbox_max.x;
		bbox.max.y = bbox_max.x;
		bbox.max.z = bbox_max.x;

		auto* const shadow_frustum = reinterpret_cast<void*>(0x00B1E998); // OBSERVED global frustum/cull object (type/layout unknown)

		const auto frustum_test_bbox = call_function<char(__thiscall*)(void*, const shadow_bbox*)>(0x00716060);
		// 0x00716060 returns 0 (outside), 1 (all planes on visible side, no straddle)
		// or 2 (at least one straddling plane). Native 0x0071EF30 only distinguishes
		// outside (0) from non-zero; do not map 1/2 onto visible_state::partial/inside.
		const char frustum_test = frustum_test_bbox(shadow_frustum, &bbox);

		if (frustum_test == 0)
		{
			struct shadow_sphere
			{
				vector3 center;
				float radius;
			};

			shadow_sphere sphere {};

			// Preserve the native helper's x87 evaluation and float store boundaries.
			const auto build_shadow_sphere = call_function<void(__thiscall*)(shadow_sphere*, const shadow_bbox*)>(0x00714FD0);
			build_shadow_sphere(&sphere, &bbox);

			vector3 scaled_direction {};
			scaled_direction.x = g_shadow_cull_direction.x * -1.0f; // 0x009C2914 observed constant -1.0f
			scaled_direction.y = g_shadow_cull_direction.y * -1.0f;
			scaled_direction.z = g_shadow_cull_direction.z * -1.0f;

			const auto frustum_test_sphere_dir = call_function<std::uint8_t(__thiscall*)(void*, const shadow_sphere*, const vector3*)>(0x00715F50);
			const std::uint8_t hit = frustum_test_sphere_dir(shadow_frustum, &sphere, &scaled_direction);

			if (hit == 0u)
			{
				return visible_state::outside;
			}

			++g_shadow_cull_visible_counter;
			return static_cast<visible_state>(hit);
		}

		// Native returns 1 for both partial and inside frustum-box results.
		return visible_state::partial;
	}

	auto view::instance::calculate_pixelation(std::uint16_t horizontal_fov) -> float
	{
		float tan = math::tan(static_cast<std::uint16_t>(horizontal_fov >> 1));

		return tan == 0.0f ? 10.0f : (static_cast<float>(directx::resolution_x >> 1) / tan);
	}

	void view::instance::calculate_view_matrices(float near_clip, float far_clip, bool calculate_frustum)
	{
		if (directx::pixel_aspect_ratio == 1.0f)
		{
			directx::recalculate_pixel_ratio(false);
		}

		view::platform_info* info = this->pinfo;

		if (this->camera != nullptr)
		{
			info->view_matrix = this->camera->current_key.view_matrix;

			if (near_clip == 0.0f)
			{
				near_clip = this->camera->current_key.near_clip;
			}

			if (far_clip == 0.0f)
			{
				far_clip = this->camera->current_key.far_clip;
			}

			float aspect_xy;

			if (this->id == view_id::player1_reflection || this->id == view_id::player2_reflection)
			{
				render_target* target = view::instance::views[this->id - view_id::player1_reflection + view_id::player1].attached_target;

				aspect_xy = static_cast<float>(target->resolution_x) / static_cast<float>(target->resolution_y);
			}
			else
			{
				render_target* target = this->attached_target;

				aspect_xy = static_cast<float>(target->resolution_x) / static_cast<float>(target->resolution_y);
			}

			float w_divident = 1.0f;
			float h_divident = 1.0f;

			if (this->id == view_id::player1 || this->id == view_id::player1_reflection || this->id == view_id::player2 || this->id == view_id::player2_reflection)
			{
				w_divident = directx::pixel_aspect_ratio;
				h_divident = 1.1594204f;
			}

			float h = h_divident / math::tan(static_cast<std::uint16_t>(this->camera->current_key.horizontal_fov >> 1));
			float w = h / (w_divident * aspect_xy);

			math::create_projection_matrix(w, h, near_clip, far_clip, info->projection_matrix);
			math::create_projection_matrix(w, h, near_clip + 0.005f, far_clip + 0.005f, info->non_jittered_projection_matrix);

			this->pixelation = view::instance::calculate_pixelation(this->camera->current_key.horizontal_fov);

			math::multiply_matrix(info->view_matrix, info->projection_matrix, info->view_projection_matrix);
			
			if (calculate_frustum)
			{
				const matrix4x4& view_projection = info->view_projection_matrix;

				vector4& plane0 = info->clipping_planes.planes[static_cast<std::uint32_t>(clipping_plane_type::left)].as_vector4();
				vector4& plane1 = info->clipping_planes.planes[static_cast<std::uint32_t>(clipping_plane_type::right)].as_vector4();
				vector4& plane2 = info->clipping_planes.planes[static_cast<std::uint32_t>(clipping_plane_type::bottom)].as_vector4();
				vector4& plane3 = info->clipping_planes.planes[static_cast<std::uint32_t>(clipping_plane_type::top)].as_vector4();
				vector4& plane4 = info->clipping_planes.planes[static_cast<std::uint32_t>(clipping_plane_type::near)].as_vector4();
				vector4& plane5 = info->clipping_planes.planes[static_cast<std::uint32_t>(clipping_plane_type::far)].as_vector4();

				plane0.x = view_projection.m14 + view_projection.m11;
				plane0.y = view_projection.m24 + view_projection.m21;
				plane0.z = view_projection.m34 + view_projection.m31;
				plane0.w = view_projection.m44 + view_projection.m41;

				plane1.x = view_projection.m14 - view_projection.m11;
				plane1.y = view_projection.m24 - view_projection.m21;
				plane1.z = view_projection.m34 - view_projection.m31;
				plane1.w = view_projection.m44 - view_projection.m41;

				plane2.x = view_projection.m14 + view_projection.m12;
				plane2.y = view_projection.m24 + view_projection.m22;
				plane2.z = view_projection.m34 + view_projection.m32;
				plane2.w = view_projection.m44 + view_projection.m42;

				plane3.x = view_projection.m14 - view_projection.m12;
				plane3.y = view_projection.m24 - view_projection.m22;
				plane3.z = view_projection.m34 - view_projection.m32;
				plane3.w = view_projection.m44 - view_projection.m42;

				plane4.x = view_projection.m13;
				plane4.y = view_projection.m23;
				plane4.z = view_projection.m33;
				plane4.w = view_projection.m43;

				plane5.x = view_projection.m14 - view_projection.m13;
				plane5.y = view_projection.m24 - view_projection.m23;
				plane5.z = view_projection.m34 - view_projection.m33;
				plane5.w = view_projection.m44 - view_projection.m43;

				plane0 *= 1.0f / ::sqrt(plane0.x * plane0.x + plane0.y * plane0.y + plane0.z * plane0.z);
				plane1 *= 1.0f / ::sqrt(plane1.x * plane1.x + plane1.y * plane1.y + plane1.z * plane1.z);
				plane2 *= 1.0f / ::sqrt(plane2.x * plane2.x + plane2.y * plane2.y + plane2.z * plane2.z);
				plane3 *= 1.0f / ::sqrt(plane3.x * plane3.x + plane3.y * plane3.y + plane3.z * plane3.z);
				plane4 *= 1.0f / ::sqrt(plane4.x * plane4.x + plane4.y * plane4.y + plane4.z * plane4.z);
				plane5 *= 1.0f / ::sqrt(plane5.x * plane5.x + plane5.y * plane5.y + plane5.z * plane5.z);

				math::multiply_matrix(info->view_matrix, info->non_jittered_projection_matrix, info->non_jittered_view_projection_matrix);
			}
		}
		else
		{
			info->view_matrix = matrix4x4::identity();
			info->projection_matrix = matrix4x4::identity();
		}
	}

	auto view::instance::get_flare_intensity() const -> float
	{
		if (this->is_in_a_tunnel(true))
		{
			return 0.0f;
		}

		if (this->rain != nullptr)
		{
			return 1.0f - this->rain->cloud_intensity;
		}

		return 1.0f;
	}

	bool view::instance::is_in_a_tunnel(bool check_overpass) const
	{
		if (this->rain == nullptr)
		{
			return false;
		}

		return this->rain->in_tunnel || (check_overpass && this->rain->in_overpass);
	}

	auto view::instance::get_camera_mover() const -> camera_mover*
	{
		const linked_node<camera_mover>* node = this->camera_mover_list.node_begin();

		if (node == nullptr || node == this->camera_mover_list.node_end())
		{
			return nullptr;
		}

		// static_cast adjusts for linked_node<camera_mover> at +0x4 in camera_mover (vptr precedes the base).
		return static_cast<camera_mover*>(const_cast<linked_node<camera_mover>*>(node));
	}

	auto view::instance::get_screen_depth(const vector3& point, const matrix4x4* trs) const -> float
	{
		vector4 local(point);

		if (trs != nullptr)
		{
			math::transform_point(*trs, local);
		}

		math::transform_point(this->pinfo->view_projection_matrix, local);

		return (this->camera->current_key.far_clip - local.z) * 100.0f;
	}

	auto view::instance::get_screen_depth(const vector3& bbox_min, const vector3& bbox_max, const matrix4x4* trs) const -> float
	{
		return this->get_screen_depth((bbox_min + bbox_max) * 0.5f, trs);
	}

	void view::instance::setup_world_light_context()
	{
		BENCHMARK();

		this->world_light_context = nullptr;

		light::context::dynamic* context = frame_pool::instance.malloc<light::context::dynamic>();

		if (context != nullptr)
		{
			const vector3& camera_pos = this->camera->current_key.position.as_vector3();
			const matrix4x4& camera_trs = this->camera->current_key.view_matrix;

			vector3 center;

			center.x = camera_pos.x - camera_trs.m13 * 10.0f; // direction.x denormalized
			center.y = camera_pos.y - camera_trs.m23 * 10.0f; // direction.y denormalized
			center.z = camera_pos.z - camera_trs.m33 * 10.0f + 4.0f; // direction.z denormalized

			light_renderer::setup_light_context(*context, light::shaper_rigorous::world, &matrix4x4::identity(), &view::instance::super_rotation, &center, this);

			math::create_look_at_matrix(sun_info::sun_origin, vector3::zero(), vector3::up(), context->local_eye);

			this->world_light_context = context;
		}
	}

	void view::instance::render(geometry::model& model, const matrix4x4* local_world, const light::context::dynamic* context, draw_flags flags, const matrix4x4* blend_trs, pca::blend_data* pca) const
	{
		BENCHMARK();

		if (geometry::solid* solid = model.solid)
		{
			geometry::platform_info* info = solid->pinfo;

			if (info->d3d_index_buffer != nullptr)
			{
				matrix4x4 shadow_trs;

				if (renderer::shadow_map_cull)
				{
					if (local_world == nullptr)
					{
						shadow_trs = *renderer::shadow_map_trs;
					}
					else
					{
						math::multiply_matrix(*local_world, *renderer::shadow_map_trs, shadow_trs);
					}

					vector3 min = solid->bbox_min;
					vector3 max = solid->bbox_max;

					math::transform_bound(shadow_trs, min, max);

					if (this->shadow_map_cull(min, max) == visible_state::outside)
					{
						return;
					}
				}

				constexpr size_t replacement_capacity = static_cast<size_t>(std::numeric_limits<decltype(geometry::solid::texture_count)>::max()) + 1u;
				geometry::replacement_texture_handle replace_table[replacement_capacity];

				model.apply_replacement_texture_table(replace_table, (flags & draw_flags::dont_fix_replacement_tex) == 0);

				bool not_fully_visible = (flags & draw_flags::fully_visible) == 0;

				for (std::uint32_t i = 0u; i < info->submesh_count; ++i)
				{
					geometry::mesh_entry& entry = info->mesh_entry_table[i];

					if (not_fully_visible && (entry.flags & 1) == 0)
					{
						if (this->get_visible_state_sb(entry.bbox_min, entry.bbox_max, local_world) == visible_state::outside)
						{
							continue;
						}

						if (renderer::shadow_map_cull)
						{
							vector3 min = entry.bbox_min;
							vector3 max = entry.bbox_max;

							math::transform_bound(shadow_trs, min, max);

							if (this->shadow_map_cull(min, max) == visible_state::outside)
							{
								continue;
							}
						}
					}

					geometry::texture_entry* texture_table = solid->textures;

					texture::info* textures[5]
					{
						texture_table[entry.diffuse_texture_index].texture_info,
						texture_table[entry.normal_texture_index].texture_info,
						texture_table[entry.height_texture_index].texture_info,
						texture_table[entry.specular_texture_index].texture_info,
						texture_table[entry.opacity_texture_index].texture_info,
					};

					if (textures[0]->key != hashing::bin_const("DEFAULTALPHA"))
					{
						effect* effect = entry.effect;

						texture::info** info_table = textures;

						const light_material::instance* material;

						if ((flags & draw_flags::use_ghost_shader) != 0 && effect->id() == shader_type::CarShader)
						{
							effect = effect_ghost_car::instance;

							info_table = texture::ghost_car_textures.pointer();
						}

						if (entry.light_material_table_index == std::numeric_limits<std::uint8_t>::max())
						{
							material = light_material::instance::deafault;
						}
						else
						{
							material = solid->light_materials[entry.light_material_table_index].light_material;
						}

						if (context == nullptr && effect->id() == shader_type::CarShader)
						{
							context = this->world_light_context;
						}

						world_renderer::create_rendering_model(entry, solid, flags, effect, info_table, local_world, context, material, blend_trs, pca);
					}
				}

				model.restore_replacement_texture_table(replace_table);
			}
		}
	}

	auto view::mode::current() -> view_mode
	{
		return view::mode::current_;
	}

	void view::mode::update()
	{
		camera_mover* player1_mover = view::instance::views[view_id::player1].get_camera_mover();

		if (player1_mover == nullptr)
		{
			view::mode::current_ = view_mode::none;
		}
		else if (view::instance::views[view_id::player2].get_camera_mover() != nullptr)
		{
			view::mode::current_ = view_mode::two_h;
		}
		else if (view::instance::views[view_id::player1_rvm].get_camera_mover() != nullptr && player1_mover->outside_pov() == 0u)
		{
			view::mode::current_ = view_mode::one_rvm;
		}
		else
		{
			view::mode::current_ = view_mode::one;
		}
	}

	void view::mode::maybe_change()
	{
		if (view::mode::requested_mode_ == view_mode::none)
		{
			view::mode::applied_mode_ = view::mode::current_;
		}
		else
		{
			view::mode::applied_mode_ = view::mode::requested_mode_;
		}

		camera_mover* player1_mover = view::instance::views[view_id::player1].get_camera_mover();

		if (view::mode::current_ == view_mode::one)
		{
			view::mode::unreferenced_camera_mover_ = player1_mover;

			if (view::instance::views[view_id::player1_rvm].get_camera_mover() != nullptr &&
				player1_mover != nullptr && player1_mover->outside_pov() == 0u &&
				feng_hud::should_rvm_be_visible())
			{
				view::mode::current_ = view_mode::one_rvm;
			}
		}
		else if (view::mode::current_ == view_mode::one_rvm)
		{
			bool keep_rear_view = false;

			if (view::instance::views[view_id::player1_rvm].get_camera_mover() != nullptr &&
				player1_mover != nullptr && player1_mover->outside_pov() == 0u &&
				feng_hud::should_rvm_be_visible())
			{
				keep_rear_view = true;
			}

			if (!keep_rear_view)
			{
				view::mode::current_ = view_mode::one;
			}
		}

		view::instance& player1_view = view::instance::views[view_id::player1];
		view::instance& rvm_view = view::instance::views[view_id::player1_rvm];
		view::instance& reflection_view = view::instance::views[view_id::player1_reflection];
		view::instance& headlight_view = view::instance::views[view_id::player1_headlight];

		if (view::mode::applied_mode_ == view_mode::none)
		{
			player1_view.attached_target->active = false;
			player1_view.active = false;
			reflection_view.attached_target->active = false;
			reflection_view.active = false;
			rvm_view.attached_target->active = false;
			rvm_view.active = false;
			headlight_view.active = false;
		}
		else if (view::mode::applied_mode_ == view_mode::one || view::mode::applied_mode_ == view_mode::one_rvm)
		{
			player1_view.attached_target->resolution_x = directx::resolution_x;
			player1_view.attached_target->resolution_y = directx::resolution_y;
			player1_view.attached_target->active = true;
			player1_view.active = true;

			reflection_view.attached_target->resolution_x = 320u;
			reflection_view.attached_target->resolution_y = 240u;
			reflection_view.attached_target->active = true;
			reflection_view.active = true;

			headlight_view.active = true;

			rvm_view.attached_target->active = true;
			rvm_view.active = true;
		}

		void* const mover_list_sentinel = reinterpret_cast<void*>(0x00B77970);
		void* mover_object = *reinterpret_cast<void**>(0x00B77970);

		if (game_flow::manager::instance.current_state != game_flow::state::racing && mover_object != mover_list_sentinel)
		{
			constexpr std::uint32_t enabled_offset = 0xBF8;   // native dword offset 0x2FE
			constexpr std::uint32_t flag_offset = 0xBFC;      // native dword offset 0x2FF
			constexpr std::uint32_t visible_offset = 0xE5C;   // native dword offset 0x397

			while (mover_object != mover_list_sentinel)
			{
				const auto field = [](void* object, std::uint32_t offset) -> std::uint32_t
				{
					return *reinterpret_cast<std::uint32_t*>(static_cast<char*>(object) + offset);
				};

				if (field(mover_object, visible_offset) == 0u && field(mover_object, flag_offset) == 1u)
				{
					headlight_view.active = field(mover_object, enabled_offset) != 0u;
				}

				mover_object = *reinterpret_cast<void**>(mover_object);
			}
		}
	}
}
