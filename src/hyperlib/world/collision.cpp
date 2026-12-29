#include <hyperlib/memory/memory.hpp>
#include <hyperlib/memory/fast_mem.hpp>
#include <hyperlib/streamer/sections.hpp>
#include <hyperlib/world/collision.hpp>
#include <hyperlib/world/grid.hpp>
#include <cstring>

namespace hyper
{
    bool collision::manager::get_world_height_at_point_rigorous(const vector3& point, float& height, vector3* normal)
    {
        // 0x00816DF0 (RET 0xC, 3 stack args).
        // Evidence: ev_e4971c556da8bd20b79a75eae91ece0745397116e6792c328d74342c4470a079
        // Local instruction listing: rea-temp/native_00816df0.txt.
        auto* maker = *reinterpret_cast<grid::maker**>(0x00B77EB8); // 0x00816DF0..0x00816DFD
        if (maker == nullptr || maker->the_grid == nullptr) // 0x00816DFB..0x00816E0C (JZ / CMP [EAX],0)
        {
            return false;
        }

        // Fast path: 0x00816D30(point, height, normal), RET 0xC, 3 stack args, ECX not read.
        // Evidence: ev_38b0e14638564e59c3ce28a22f06060bc36e7ce6aa93d53ce2bd933984a465ab (62 instructions).
        const auto get_world_height_fast =
            call_function<bool(__stdcall*)(const vector3*, float*, vector3*)>(0x00816D30);
        if (get_world_height_fast(&point, &height, normal)) // 0x00816E2A..0x00816E31
        {
            return true; // 0x00816EEE..0x00816EF9
        }

        // Fallback ray: {p.x, p.y - 2.0f, p.z, 1.0f, p.x, p.y + 1000.0f, p.z, 1.0f}.
        // 2.0f @ 0x009C5DA8 (0x00816E47), 1000.0f @ 0x009C6B88 (0x00816E6D).
        float ray[8] {}; // 0x00816E37..0x00816E93
        ray[0] = point.x;
        ray[1] = point.y - 2.0f;
        ray[2] = point.z;
        ray[3] = 1.0f;
        ray[4] = point.x;
        ray[5] = point.y + 1000.0f;
        ray[6] = point.z;
        ray[7] = 1.0f;

        // Result buffer (0x58 bytes), initialized by 0x00404A20 (ECX = result, __thiscall void).
        // Evidence: ev_805a3c3342656aeca3e03ed4ea850450f1d9b8481798bd3d6ff9cfd6195644aa (48 instructions).
        alignas(16) std::uint8_t result[0x58] {};
        call_function<void(__thiscall*)(void*)>(0x00404A20)(result); // 0x00816E97

        // Context {0, 3} passed as ECX to 0x00814D70(ray, result, 1), RET 0xC, 3 stack args.
        // Callee: writes *(uint32*)(ECX+4)=flags, *(uint8*)(result+0x51)=0 then 1 on hit,
        // *(float*)(result+0x04)=height, *(vector3*)(result+0x10)=normal.
        // Evidence: ev_39d2b6f25f952842f6370c8487bc799e9128d5f4fd0edac3b904978a185681f7 (261 instructions).
        std::uint32_t context[2] { 0u, 3u }; // 0x00816EAC/0x00816EB4
        call_function<void(__thiscall*)(void*, const float*, void*, std::int32_t)>(0x00814D70)(context, ray, result, 1); // 0x00816EBC

        const std::uint8_t hit = result[0x51]; // 0x00816EC1
        if (hit != 1u) // 0x00816EC8..0x00816ECE (TEST AL,AL; JZ fail; CMP AL,1; JNZ fail)
        {
            return false; // 0x00816EFC..0x00816F07 (*height not written)
        }

        std::memcpy(&height, result + 0x04, sizeof(height));
        if (normal != nullptr) // 0x00816ED0/0x00816ED8
        {
            std::memcpy(normal, result + 0x10, sizeof(*normal));
        }

        return true; // 0x00816EEE..0x00816EF9
    }

    void collision::assets::ctor(assets& ref)
    {
        new (&ref) assets();
    }

    void collision::assets::dtor(assets& ref)
    {
        ref.~assets();
    }

    collision::assets::assets() :
        waiting_add_trigger_list(),
        static_instances(),
        static_objects(),
        pack_load_callback_count(0u),
        pack_load_callbacks{},
        static_triggers()
    {
#if defined(_DEBUG)
        collision::managed_instance_map* instance_map = reinterpret_cast<collision::managed_instance_map*>(memory::malloc_debug(sizeof(collision::managed_instance_map), 0x00u, __FILE__, __LINE__));
#else
        collision::managed_instance_map* instance_map = reinterpret_cast<collision::managed_instance_map*>(memory::malloc(sizeof(collision::managed_instance_map), 0x00u));
#endif
        if (instance_map != nullptr)
        {
            new (instance_map) collision::managed_instance_map();
        }

        this->managed_instances = instance_map;
        this->managed_instances_index = 0x8000;

#if defined(_DEBUG)
        collision::object_map* object_map = reinterpret_cast<collision::object_map*>(memory::malloc_debug(sizeof(collision::object_map), 0x00u, __FILE__, __LINE__));
#else
        collision::object_map* object_map = reinterpret_cast<collision::object_map*>(memory::malloc(sizeof(collision::object_map), 0x00u));
#endif
        if (object_map != nullptr)
        {
            new (object_map) collision::object_map();
        }

        this->managed_objects = object_map;
        this->managed_objects_index = 0x8000;
#if defined(_DEBUG)
        pack::packs = reinterpret_cast<pack**>(memory::malloc_debug(sizeof(pack*) * game_provider::maximum_sections(), 0x00u, __FILE__, __LINE__));
#else
        pack::packs = reinterpret_cast<pack**>(memory::malloc(sizeof(pack*) * game_provider::maximum_sections(), 0x00u));
#endif
        if (pack::packs != nullptr)
        {
            pack::pack_count = game_provider::maximum_sections();

            ::memset(pack::packs, 0, sizeof(pack*) * pack::pack_count);
        }
        else
        {
            pack::pack_count = 0u;
        }

        for (const uintptr_t address :
        {
            0x00812879u, // WCollisionMgr::GetInstanceListGuts
            0x00812B89u, // WCollisionMgr::GetInstanceListGuts
            0x00812E69u, // WCollisionMgr::GetObjectListGuts
        })
        {
            hook::set<std::uint16_t>(address, pack::pack_count);
        }
    }

    collision::assets::~assets()
    {
        pack** packs = pack::packs;

        if (packs != nullptr)
        {
            std::uint32_t pack_count = pack::pack_count;

            for (std::uint32_t i = 0u; i < pack_count; ++i)
            {
                pack* current = packs[i];

                if (current != nullptr)
                {
                    for (std::uint32_t k = 0u; k < current->instance_count; ++k)
                    {
                        current->instances[k].attached_article = nullptr;
                    }

                    current->section_number = 0u;
                    current->instances = nullptr;
                    current->instance_count = 0u;
                    current->objects = nullptr;
                    current->object_count = 0u;

                    fast_mem::instance.free(current, sizeof(pack), nullptr);

                    packs[i] = nullptr;
                }
            }

            memory::free(packs);
        }

        pack::packs = nullptr;
        pack::pack_count = 0u;

        for (const uintptr_t address :
        {
            0x00812879u, // WCollisionMgr::GetInstanceListGuts
            0x00812B89u, // WCollisionMgr::GetInstanceListGuts
            0x00812E69u, // WCollisionMgr::GetObjectListGuts
        })
        {
            hook::set<std::uint16_t>(address, 0u);
        }

        if (this->managed_instances != nullptr)
        {
            this->managed_instances->~managed_instance_map();

            memory::free(this->managed_instances);

            this->managed_instances = nullptr;
        }

        if (this->managed_objects != nullptr)
        {
            for (auto i = this->managed_objects->begin(); i != this->managed_objects->end(); ++i)
            {
                // 0x006A1590 (ev_153602ba...): JMP dword ptr [0x009C1258].
                // Call the EXE's CRT free through its IAT so the same heap is used.
                (*reinterpret_cast<void(__cdecl**)(void*)>(0x009C1258))(i->second);
            }

            this->managed_objects->~object_map();

            memory::free(this->managed_objects);

            this->managed_objects = nullptr;
        }
    }
}
