# Slot pool regression test

From an x86 Visual Studio developer command prompt in the repository root, run:

```bat
tools\tests\run_slot_pool_flush.bat
tools\tests\run_slot_pool_flush.bat debug
```

The test compiles the actual `slot_pool.cpp` with a small mock allocator and logger. It checks flushing empty, expanded, and repeatedly flushed pools, followed by array and individual allocation and trimming. Build output is placed in `build\tests\slot_pool_flush`. It does not test the game's allocator or the original executable.
