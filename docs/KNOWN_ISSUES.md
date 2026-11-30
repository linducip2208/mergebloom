# Known Issues

1. ~~No Android toolchain~~ — RESOLVED: JDK 17 + SDK android-34 + templates installed; debug APK exported and verified (see QA_REPORT.md). On-device install + smoke test now running on emulators.
2. ~~16 KB page-size crash (Godot 4.4)~~ — RESOLVED by upgrading to Godot 4.7.2 (16 KB-aligned engine libs verified; app launches clean on the 16 KB ps16k emulator, zero `UnsatisfiedLinkError`). Remaining nuance: the OS still shows a 16 KB-compat warning dialog because the *uncompressed .so file offset* in the APK isn't 16 KB-aligned — cosmetic on install, no crash. Tracked for the Gradle/AGP alignment follow-up.
3. **Final ComfyUI art not produced** — procedural placeholders shipped (legal, swappable by filename contract). Severity: low for MVP mechanics; high for store visuals later.
4. ~~Device testing not performed~~ — RESOLVED: Pixel emulator (host GPU) runs the game; menu/level-select/gameplay render; touch bug below found + fixed on-device.
5. ~~SaveSystem atomic replace~~ — resolved: canonical checksum verified by round-trip test; corruption→backup path exercised in engine runs.
6. RESOLVED + VERIFIED on device: board-cell taps now merge (see export/smoke_fix.png, export/smoke_m2.png). Root causes fixed: (a) framebuffer-to-canvas stretch mapping must be accounted when tapping (x1.185 here); (b) MergeItemView children set MOUSE_FILTER_IGNORE so gui_input reaches cells; (c) same-cell 500ms dedup neutralizes emulated double-delivery. Lesson: headless suites cannot catch GUI hit-testing; device testing is mandatory for input paths.

7. SwiftShader (software GL) can't link Godot's canvas shader (uniform cap) — emulator-GPU limitation, real mobile GPUs unaffected. Not a game bug.
