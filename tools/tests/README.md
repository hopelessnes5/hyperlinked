These are reference commands for the existing harnesses. The current project instructions prohibit running builds or mechanical tests.

# Slot pool regression test

From an x86 Visual Studio developer command prompt in the repository root, run:

```bat
tools\tests\run_slot_pool_flush.bat
tools\tests\run_slot_pool_flush.bat debug
```

The test compiles the actual `slot_pool.cpp` with a small mock allocator and logger. It checks flushing empty, expanded, and repeatedly flushed pools, followed by array and individual allocation and trimming. Build output is placed in `build\tests\slot_pool_flush`. It does not test the game's allocator or the original executable.

# Frame pool failure regression test

In an x86 Visual Studio developer command prompt, run:

```bat
tools\tests\run_frame_pool_failure.bat
tools\tests\run_frame_pool_failure.bat debug
```

The test compiles the actual `frame_pool.cpp` with a mock allocator and logger. It forces expansion failure, checks previous data and remaining capacity, retries successfully, and checks allocations after reset and destruction. It does not exercise the game allocator or the original executable. Build output is placed in `build\tests\frame_pool_failure`.

# Scenery culling regression test

In an x86 Visual Studio developer command prompt with Python on PATH, run:

```bat
tools\tests\run_scenery_culling.bat
tools\tests\run_scenery_culling.bat debug
```

The script extracts the tested method definitions directly from the current `culling.cpp` into the mode-specific build directory. This avoids linking the complete game integration and its globals bound to game addresses. Extraction depends on the current method formatting and indentation; if the methods cannot be uniquely extracted, the test fails and the extractor must be updated.

The harness uses real project types with mocked view, allocation, transform, and flare dependencies. It checks marker caching and flare distance boundaries. The no-model pixel threshold cases supply a mocked pixel size and use a full draw buffer; they check calls to the view marker, not actual flare allocation or geometry selection. The harness does not run the game, the original executable, or actual rendering and cannot validate the mocked dependencies.
