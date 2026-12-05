#include <hyperlib/assets/scenery.hpp>
#include <hyperlib/renderer/view.hpp>
#define private public
#include <hyperlib/renderer/culling.hpp>
#undef private
#include <hyperlib/assets/flares.hpp>
#include <hyperlib/memory/frame_pool.hpp>
#include <cstdio>
#include <cstdlib>
namespace hyper {
struct options { static std::uint32_t shadow_detail, world_detail; };
struct rain { float road_dampness; };
struct flare_renderer {
    static bool can_render_flares_in_view(view_id);
    static bool is_friend_flare_view_already_committed(view_id);
    static auto create_flare_view_mask(view_id) -> std::uint32_t;
    static auto get_next_flare(std::uint32_t) -> flare::instance*;
    static void remove_current_flare();
};
}
#include "check_cull_methods.inc"

using namespace hyper;
static int view_checks, view_marks, allocations, matrix_calls;
static std::uint32_t test_pixels;
static view_mode test_mode;
static bool supported = true;
static flare::instance flare_result{};
static void check(bool result, const char* message) {
    if (!result) { std::fprintf(stderr, "%s\n", message); std::abort(); }
}

namespace hyper {
std::uint32_t options::shadow_detail = 0, options::world_detail = 0;
auto view::mode::current() -> view_mode { return test_mode; }
auto view::platform_interface::get_visible_state_sb(const vector3&, const vector3&, const matrix4x4*) const -> visible_state { return visible_state::inside; }
auto grand_scenery_cull_info::get_pixel_size(const scenery_cull_info&, const vector3&, float, float& distance) -> std::uint32_t { distance = 0; return test_pixels; }
auto bench::get_free_bench_id(const char*) -> std::uint32_t { marks_.emplace_back(); return static_cast<std::uint32_t>(marks_.size() - 1); }
void math::transform_point(const matrix4x4&, vector3&) {}
auto vector2::normalized() const -> vector2 { std::abort(); }
void grand_scenery_cull_info::create_wind_matrix(const view::instance*, std::uint32_t, matrix4x4&) { std::abort(); }
geometry::model::model() : solid(nullptr) {}
geometry::model::~model() {}
frame_pool frame_pool::instance;
frame_pool::frame_pool() {}
frame_pool::~frame_pool() {}
auto frame_pool::malloc(alloc_size_t) -> void* { ++matrix_calls; return nullptr; }
bool flare_renderer::can_render_flares_in_view(view_id) { ++view_checks; return supported; }
bool flare_renderer::is_friend_flare_view_already_committed(view_id) { ++view_marks; return false; }
auto flare_renderer::create_flare_view_mask(view_id) -> std::uint32_t { return 1; }
auto flare_renderer::get_next_flare(std::uint32_t) -> flare::instance* { ++allocations; return &flare_result; }
void flare_renderer::remove_current_flare() { --allocations; }
}

int main() {
    grand_scenery_cull_info culler{};
    scenery::info info{};
    scenery::instance instance{};
    geometry::model c{};
    geometry::solid solid{};
    geometry::position_marker marker{};
    marker.iparam = 6;
    geometry::model a{};
    a.solid = &solid;
    scenery_cull_info cull{};
    view::instance view{};
    cull.view = &view;
    view.id = view_id::player1;
    const auto commit = [&] { return culler.commit_scenery(instance, info, cull, model_lod::a, visible_state::inside); };

    info.flags = 0x102;
    check(!commit() && info.flags == 0x103 && view_checks == 0, "null C ignores preexisting result until retry");
    check(!commit() && view_checks == 1 && view_marks == 1 && allocations == 0, "cached stale positive must record view without dereference");
    info.flags = 0x100;
    info.models[2] = &c;
    check(!commit() && info.flags == 0x100, "pending solid retried");
    c.solid = &solid;
    solid.position_marker_count = 1;
    check(!commit() && info.flags == 0x101 && allocations == 0, "null marker table cached negative");
    info.flags = 0x100;
    solid.position_markers = &marker;
    check(!commit() && info.flags == 0x103 && allocations == 1, "markers emitted before missing visible model exit");
    info.models[0] = &a;
    check(!commit() && allocations == 2, "markers emitted before full draw buffer exit");
    scenery_draw_info draw[1]{};
    cull.current_draw_info = draw;
    cull.top_draw_info = draw + 1;
    check(!commit() && allocations == 3 && matrix_calls == 1, "markers emitted before failed matrix allocation");
    instance.flags = instance_flags::identity_matrix;
    check(commit() && allocations == 4 && draw[0].instance == &instance, "geometry commit");
    solid.position_markers = nullptr;
    check(!commit() && allocations == 4 && view_marks == 6, "cached positive missing marker array records view");
    solid.position_markers = &marker;
    solid.position_marker_count = 0;
    check(!commit() && allocations == 4 && view_marks == 7, "cached positive zero marker count records view");
    c.solid = nullptr;
    check(!commit() && allocations == 4 && view_marks == 8, "cached positive pending solid records view");
    supported = false;
    check(!commit() && view_marks == 8, "unsupported view remains unmarked");
    supported = true;
    c.solid = &solid;
    solid.position_marker_count = 1;
    for (view_id id : {view_id::player1, view_id::player2, view_id::player1_rvm,
                       view_id::player1_reflection, view_id::player2_reflection,
                       view_id::env_z_pos, view_id::env_x_pos, view_id::env_z_neg,
                       view_id::env_x_neg, view_id::env_y_pos, view_id::env_y_neg}) {
        view.id = id;
        const float limit = (id == view_id::player1 || id == view_id::player2) ? 500.0f : 100.0f;
        for (int offset : {-1, 0, 1}) {
            marker.matrix.m41 = limit + static_cast<float>(offset);
            const int before = allocations;
            commit();
            check(allocations == before + (offset <= 0 ? 1 : 0), "distance boundary");
        }
    }
    scenery::pack pack{};
    pack.instances = span<scenery::instance>(&instance, 1);
    pack.infos = span<scenery::info>(&info, 1);
    instance.scenery_info_number = 0;
    instance.flags = static_cast<instance_flags>(0);
    cull.preculler_section_number = -1;
    marker.matrix.m41 = 0;
    view.id = view_id::player1;
    for (auto mode : {view_mode::one, view_mode::two_h}) {
        test_mode = mode;
        cull.flags = static_cast<instance_flags>(0);
        for (auto pixels : {0u, 1u, 2u, 17u, 18u, 22u, 23u}) {
            test_pixels = pixels;
            const int before = view_marks;
            culler.draw_a_scenery(pack, 0, cull, visible_state::inside);
            check(view_marks == before + (pixels > 1 ? 1 : 0), "normal view pixel threshold");
        }
    }
    for (auto flags : {instance_flags::environment_map, instance_flags::reflection, instance_flags::include_rear_view}) {
        cull.flags = flags;
        instance.flags = flags == instance_flags::include_rear_view ? instance_flags::include_rear_view : static_cast<instance_flags>(0);
        for (auto pixels : {1u, 2u, 31u, 32u}) {
            test_pixels = pixels;
            const int before = view_marks;
            culler.draw_a_scenery(pack, 0, cull, visible_state::inside);
            check(view_marks == before + (pixels > 1 ? 1 : 0), "special view pixel threshold");
        }
    }
    cull.flags = instance_flags::environment_map;
    instance.flags = instance_flags::chopped_roadway;
    for (auto pixels : {1u, 2u, 31u, 32u}) {
        test_pixels = pixels;
        const int before = view_marks;
        culler.draw_a_scenery(pack, 0, cull, visible_state::inside);
        check(view_marks == before + (pixels > 1 ? 1 : 0), "chopped road threshold");
    }
    cull.flags = static_cast<instance_flags>(0);
    instance.flags = instance_flags::visible_further;
    test_mode = view_mode::one;
    for (auto pixels : {1u, 2u, 7u, 8u}) {
        test_pixels = pixels;
        const int before = view_marks;
        culler.draw_a_scenery(pack, 0, cull, visible_state::inside);
        check(view_marks == before + (pixels > 1 ? 1 : 0), "visible further threshold");
    }
    std::puts("culling cases passed");
}
