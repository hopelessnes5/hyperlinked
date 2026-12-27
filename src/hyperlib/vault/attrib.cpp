#include <hyperlib/vault/attrib.hpp>
#include <hyperlib/memory/fast_mem.hpp>
#include <new>

namespace hyper
{
	namespace
	{
		// 0x00461340. The public collection constructor always passes port zero.
		void initialize_instance(attrib::instance& target, attrib::collection* collection, std::uint32_t port)
		{
			target.collection = collection;
			target.layout = nullptr;
			target.message_port = port;
			target.flags = 0u;
			if (collection != nullptr)
			{
				target.flags = collection->source == nullptr ? 1u : 0u;
				target.layout = collection->layout;
				++collection->table.reference_count;
			}
		}

		struct pending_collection : linked_node<pending_collection>
		{
			attrib::collection* value;
		};

		ASSERT_SIZE(pending_collection, 0x0C);

		struct pending_list
		{
			linked_list<pending_collection> entries;
			std::uint32_t count;
		};

		ASSERT_SIZE(pending_list, 0x0C);

		// 0x00468CC0 queues each collection at most once, even after a reacquisition.
		void enqueue_collection(attrib::collection* value, pending_list& pending)
		{
			for (auto* entry = pending.entries.begin(); entry != pending.entries.end(); entry = entry->next())
			{
				if (entry->value == value)
				{
					return;
				}
			}

			void* storage = fast_mem::instance.malloc(sizeof(pending_collection), nullptr);
			if (storage == nullptr)
			{
				// Native OOM faults at 0x0060BAB7. If execution resumes with null, 0x00468CF6 still writes the node.
				PRINT_FATAL("Cannot queue attribute collection 0x%08X after release", value->key);
				return;
			}

			auto* entry = ::new (storage) pending_collection;
			entry->value = value;
			pending.entries.add(entry);
			++pending.count;
		}
	}

	attrib::instance::instance(attrib::collection* with_collection)
	{
		initialize_instance(*this, with_collection, 0u);
	}

	attrib::instance::~instance()
	{
		if (collection == nullptr)
		{
			return;
		}

		auto& references = collection->table.reference_count;
		if (references > 1u)
		{
			--references;
			return;
		}

		// 0x00469870 also queues an already-zero count instead of wrapping it.
		references = 0u;
		auto* state = reinterpret_cast<std::uint8_t*>(attrib::database::instance->privates);
		enqueue_collection(collection, *reinterpret_cast<pending_list*>(state + 0x44));
	}

	auto attrib::node::get(attrib::collection* collection) const -> void*
	{
		return reinterpret_cast<void*(__thiscall*)(decltype(this), void*, attrib::collection*)>(0x00462BB0)(this, collection->layout, collection);
	}

	auto attrib::cls::collection(std::uint32_t collection_key) -> attrib::collection*
	{
		return collection::find(this->key, collection_key);
	}
}
