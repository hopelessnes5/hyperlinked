---
name: hyperlinked-reconstruction
description: Reconstruct Hyperlinked native game behavior by comparing current source with read-only REA/Ghidra executable evidence; use for reverse-engineering functions, layouts, detours, or streaming ownership.
---

# Hyperlinked reconstruction

Read the current repository instructions and source before acting. Follow the user's current scope and restrictions. Work inside the workspace; inspect the original executable with REA/Ghidra read-only. Where temporary paths are needed, set `TEMP` and `TMP` to workspace directories for the REA process.

Trace the actual call path and data ownership in `src/hyperlib` and the detours in `src/hyperlinked/patches`. Separate native EXE behavior, the project's reconstruction, intentional divergences, and behavior actually observed in game. Do not treat addresses, layouts, timestamps, cached contexts, or non-null pointers as proof of validity or lifetime across frames or streaming. For renderer and plugin data flow, also use `hyperlinked-render-data` when installed.

Use saved evidence under `rea-temp/` when present; it is ignored and local to this checkout. `references/evidence.md` lists useful verified starting points, not proof that the current executable or code matches. Check the evidence and the current owner before changing behavior. If pseudocode has unresolved types or calling conventions, use instruction evidence and follow the relevant callers; keep unresolved behavior explicit instead of inventing it.

Prefer readable C++ that preserves the established ABI and object lifetime. Treat related camera, light, and draw-flow changes as one coherent unit, and include documentation updates when they change the integration contract. Follow the current task's independent-review and commit instructions. Report logical checks separately from unperformed builds, tests, and in-game validation.
