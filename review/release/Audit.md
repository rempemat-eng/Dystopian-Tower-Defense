# Dustline 2.0.0 · Mac export audit

[Build log](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50160523616) · [Asset checksums](../pass/2.0.0/SHA256SUMS) · [Test candidate checklist](README.md)

This record covers the universal playtest ZIP exported from [b2f885be](https://github.com/rempemat-eng/Dystopian-Tower-Defense/commit/b2f885beec92e8569ca98fdc050c708d1dbeb938). The tag also includes the review records and release tools. Changing a signature, adding a notarisation ticket or repacking the app changes the ZIP hash. Record each shipping file separately.

| Check | Evidence |
|---|---|
| Download | Dustline-2.0.0-macOS.zip · 148,323,396 bytes |
| ZIP SHA-256 | `0a818f25eba62b09e665b75de24ab3b69ffbe8ab2fce45f1690ec74696c8f89c` |
| Game pack SHA-256 | `d2f99126fa4e93631e2f823cc5b406df3fdacb62da77bf9c7743983a01f2d2be` |
| Bundle | com.rempemat.dustline · 2.0.0 · Retina enabled · strategy game |
| Declared minimum | macOS 13 on arm64 and 11 on Intel. These are template declarations. |
| Integrity | 20,084 signed pages verified on arm64 and 21,117 on x86_64, both ad hoc |
| Layout | Nine ZIP members. One executable. Archive paths, CRCs and resource seals passed. |
| Contents | 700 unique pack entries. All 16 districts and five access scripts present. No test, review or tools directory. |
| Licences | Godot and Barlow notices present both inside and beside the app |
| Smoke test | Exported pack started on Linux with Godot 4.7.2. The test did not execute either Mac binary. |

Six offline preflight tests covered archive structure, paths, aliases, links, bad digests and versions. The downloaded candidate passed the [archive preflight](../../tools/release/preflight.py). The [hosted render survey](../pass/2.0.0/High.md) runs from source. The physical M4 Max and Intel launch checks, Apple Developer ID signing, Gatekeeper assessment and notarisation remain open.
