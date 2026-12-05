# Local evidence starting points

These IDs refer to local, ignored REA JSON files. They identify observations on the examined executable, not a guarantee of compatibility with another executable or current project behavior. Recheck the relevant record and source before relying on them.

The recorded subject is the local x86 PE `O:\Need_for_Speed_-_Carbon\NFSC.exe`, SHA-256 `5079564ca702a0556c5da78981d938a790d16d551f4936b8c3241d6cfd8088fc`, analyzed by Ghidra 12.1.3. Paths and evidence files are machine-local; verify the executable, address mapping, and modifications before applying these addresses elsewhere.

- `rea-temp/camera-light2.json`, `0x00559DE0`: `ev_c6d6244560307ec454fdf6ef31e27976cb23ee53714caeca8d84b9678e96718e`; its instruction record is `ev_25d1c263e06cc8525b39d7925e18186c95dbac9c374bced7146f17ce6cb9972e`. The observed call passes `0x00B1DEF0` as the instance matrix. The project identifies this address as its identity matrix in `src/hyperlib/math.hpp`; runtime contents still need verification.
- `rea-temp/camera-light2.json`, `0x007472D0`: `ev_7a528ca124393c22b0fe0f91022a04b072b68c53e37f63ff86958d4372069880`; the observed setup passes the instance matrix's translation to light setup and a separate center to envmap setup.
- `rea-temp/camera-light2.json`, `0x007381A0`: `ev_0d22d3fb2a82da6c41060c1434e771c5171d29512c51c96f462d9ff7b677b0b5`; internal light-query behavior. The pseudocode has type-recovery limitations, so confirm sensitive details in instruction evidence.
- `rea-temp/shaper-assembly.json`, `0x00746A00`: pseudocode `ev_1f4d3b9f34715bd7e7b82e4fe45ee53d9ed8046b707be86a572f52677df6d4b0`, instructions `ev_49fe10ed9b0cf16164c7e0a920149131c9606b6ef4ff8900f2b3720ea14fb13a`. The project intentionally retains its own behavior for sun shaper modes; consult the renderer document and current source before changing it.
