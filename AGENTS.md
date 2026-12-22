# Project instructions

- Follow `C:\Users\test drive\.codex\RTK.md` for shell commands.
- Keep project changes and generated working files inside `F:\repos\hyperlinked`. Treat the user's game-reconstruction work as authorized project work; do not infer unrelated intent.
- When comparing with the original executable, use REA/Ghidra read-only. Compare evidence with the current source, distinguish observations from assumptions, and preserve uncertainty where types, ownership, or runtime behavior are not established.
- The latest user instruction prohibits builds and mechanical tests. Do not run them unless the user changes that instruction. Explain what was checked logically and what remains unverified.
- When committing is authorized, group related work into substantial thematic commits; avoid splitting one direction into small commits. Follow the review requirements of the current task.
- Start with `docs/README.md`: it indexes the research notes and subsystem documentation. File mentions are navigation aids, not proof that every behavior is fully documented; verify relevant claims against current source. Update the relevant page when behavior or structure changes.
- For render, camera, lighting, and plugin integration context, start with `docs/RENDER_CAMERA_LIGHTS.md` and the current source. `rea-temp/` is ignored local evidence and may not exist in another checkout; do not assume it is distributed or current.
- Use `.agents/skills/hyperlinked-reconstruction/SKILL.md` for native EXE/source comparisons and `.agents/skills/hyperlinked-render-data/SKILL.md` for renderer, camera, light, and plugin data-flow work.
- After changing reconstructed behavior, update the matching address in `docs/progress/functions.json`. Keep subsystem names stable. Record partial bodies as `partial`, established contracts as `studied`, and unclassified entries as `unknown`. Use `done` only for a reviewed C++ implementation. Refresh the map and daily history as described in README. Hook registration alone does not establish reconstruction.
