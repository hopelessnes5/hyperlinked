---
name: hyperlinked-render-data
description: Trace Hyperlinked camera, render, geometry, material, and light data for a game integration or in-process plugin; use when changing these paths or documenting snapshot and lifetime boundaries.
---

# Hyperlinked render data

Start with `docs/RENDER_CAMERA_LIGHTS.md`, then verify its claims against the current source. For native behavior comparisons, also use `hyperlinked-reconstruction` when installed. Follow the current repository and user instructions.

Trace the complete relevant path: camera and view updates, render phase and view selection, light query and context, rendering-model creation, and per-pass submission. Distinguish source data from aggregated light contexts and temporary draw queues; check frame-pool reset, streaming, reset/movie branches, and pointer ownership before proposing a snapshot point. Consider inactive views, multiple passes, skinning, unavailable CPU geometry, and queue limits where applicable.

Compare layouts, coordinates, matrix order, FOV representation, context cache keys, and call arguments with their actual producers and consumers. For vector data, check which components are written and read rather than assuming helper names imply four-component arithmetic. State which data is only inferred from static source or executable evidence; do not claim a complete scene or validated in-game behavior without observations. Prefer coherent changes and documentation for a single integration direction, and follow the task's review and commit instructions.
