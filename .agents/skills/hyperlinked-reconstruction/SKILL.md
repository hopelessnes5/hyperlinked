---
name: hyperlinked-reconstruction
description: Reconstruct Hyperlinked native game behavior by comparing current source with read-only REA/Ghidra executable evidence; use for reverse-engineering functions, layouts, detours, or streaming ownership.
---

# Hyperlinked reconstruction

Read the current repository instructions and source before acting. Follow the user's current scope and restrictions. Work inside the workspace; inspect the original executable with REA/Ghidra read-only. Where temporary paths are needed, set `TEMP` and `TMP` to workspace directories for the REA process.

For coordinating related work, see the project guidance in `docs/RECONSTRUCTION_WORKFLOW.md`. Its AnyPS5 references are background, not additional project requirements.

Trace the actual call path and data ownership in `src/hyperlib` and the detours in `src/hyperlinked/patches`. Separate native EXE behavior, the project's reconstruction, intentional divergences, and behavior actually observed in game. Do not treat addresses, layouts, timestamps, cached contexts, or non-null pointers as proof of validity or lifetime across frames or streaming. For renderer and plugin data flow, also use `hyperlinked-render-data` when installed.

Use saved evidence under `rea-temp/` when present; it is ignored and local to this checkout. Read [references/evidence.md](references/evidence.md) when investigating the listed slot pool, camera or lighting paths. Its records describe one examined executable, not necessarily the current binary or source. Check the evidence and the current owner before changing behavior. When reviewing the function registry, trace the address through the adapter to the implementation. A direct call back to the same address is still a native dependency. Pseudocode can hide untouched fields or misidentify types and calling conventions: compare relevant instructions and follow callers when these details affect the change; keep unresolved behavior explicit instead of inventing it.

For embedded lists, track each address from its own base (owner, package, node, payload). Record the index at the load itself. In Car Lights the falloff load follows an increment, so its table starts one float later than the displacement suggests. Ghidra can introduce [PTRADD and PTRSUB during analysis](https://ghidra.re/ghidra_docs/languages/html/additionalpcode.html). Confirm strides and offsets against the actual accesses. Trace removal through writes to both neighboring links, which can bypass every direct reference to the global list head.

Prefer readable C++ that preserves the established ABI and object lifetime. Treat related camera, light, and draw-flow changes as one coherent unit, and include documentation updates when they change the integration contract. Follow the current task's independent-review and commit instructions. Report logical checks separately from unperformed builds, tests, and in-game validation.
