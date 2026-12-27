# Project instructions

## Fidelity to NFSC.exe

- Reconstruct the observed behavior of the target executable, including game bugs, odd branches, side effects, untouched fields and failure paths. Correct mistakes in the reconstruction only. Keep game fixes and enhancements in NFSC-Fixes under a separate user request.
- Existing defensive differences are review debt. Do not silently add guards, fallback values, initialization, retries or different error handling. If exact behavior is unresolved, preserve a verified native route without detour recursion and isolate the partial C++ path.
- Require a distinguishing input, original instruction addresses, C++ effect and caller-visible outcome for every discrepancy. Check called helpers and active detours. A known behavior difference precludes `done`, even after a prior review.

## Working rules

- Follow `C:\Users\test drive\.codex\RTK.md` for shell commands.
- Keep project changes and generated working files inside `F:\repos\hyperlinked`. Treat the user's game-reconstruction work as authorized project work; do not infer unrelated intent.
- When comparing with the original executable, use REA/Ghidra read-only. Compare evidence with the current source, distinguish observations from assumptions, and preserve uncertainty where types, ownership, or runtime behavior are not established.
- The latest user instruction prohibits builds and mechanical tests. Do not run them unless the user changes that instruction. Explain what was checked logically and what remains unverified.
- When committing is authorized, group related work into substantial thematic commits; avoid splitting one direction into small commits. Follow the review requirements of the current task.
- Start with `docs/README.md`: it indexes the research notes and subsystem documentation. File mentions are navigation aids, not proof that every behavior is fully documented; verify relevant claims against current source. Update the relevant page when behavior or structure changes.
- For render, camera, lighting, and plugin integration context, start with `docs/RENDER_CAMERA_LIGHTS.md` and the current source. `rea-temp/` is ignored local evidence and may not exist in another checkout; do not assume it is distributed or current.
- Use `.agents/skills/hyperlinked-reconstruction/SKILL.md` for native EXE/source comparisons and `.agents/skills/hyperlinked-render-data/SKILL.md` for renderer, camera, light, and plugin data-flow work.
- After changing reconstructed behavior, update the matching address in `docs/progress/functions.json`. Keep subsystem names stable. Record partial bodies as `partial`, established contracts as `studied`, and unclassified entries as `unknown`. Use `done` only for a reviewed C++ implementation. Refresh the map and daily history as described in README. For both `done` and `partial`, point `source` to a nonempty implementation file under `src/`. A hook, an adapter forwarding to the same EXE entry, or a filename alone cannot establish reconstruction. Record the observed effect or remaining gap in `note`. Keep binary equivalence and runtime verification separate.
