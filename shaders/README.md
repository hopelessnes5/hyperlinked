# Decompiled NFSC effect sources

`nfsc/*.fx` are HLSL reconstructions of every effect shipped in `NFSC.exe`
(SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`).

## Provenance

The effects are stored as PE resources in `RCData` (resource type 10), one
`IDI_*_FX` entry per shader type; `docs/SHADERS.md` describes the engine-side
loading. The files were decompiled from those compiled D3DX9 effect binaries
with [HlslDecompiler](https://github.com/AndresTraks/HlslDecompiler)
(`fx_2_0` support), run from its prebuilt .NET assembly:

```
dotnet exec --runtimeconfig <runtimeconfig.json> HlslDecompiler.dll \
    -o shaders/nfsc/IDI_WORLD_FX.fx <NFSC install>/RCData/IDI_WORLD_FX
```

Each file is one complete effect: shared uniform declarations, sampler states,
vertex/pixel shader functions and the `technique`/`pass` blocks with their
`shader` detail annotations. The decompiler did not require any per-effect
manual fixes; all 30 effects produced output.

## Caveats

- This is decompiler output, not the original source. Register names, uniform
  names from the constant table and control-flow structure are recovered
  heuristically; the HLSL may not compile as-is.
- `IDI_WORLDMIN_FX` and `IDI_WORLDNORMALMAPNOFOG_FX` contain fixed-function
  passes only, so they have no shader functions.
- The files are research references: `hyperlinked` does not compile or embed
  them.
