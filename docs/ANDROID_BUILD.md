# Android Build

Package: `com.mergebloom.game` · Name: Merge & Bloom · v1.0.0 (code 1) · portrait · min SDK per Godot 4.7 defaults (API 24+), target 34 · permissions: INTERNET, ACCESS_NETWORK_STATE, AD_ID (ads only) · renderer gl_compatibility.

## Validated toolchain (2026-11-30, this machine)
- Godot 4.7.2 stable (win64 editor, headless) + export templates `4.7.2.stable` (incl. `android_source.zip` installed to `android/build/` + `android/.build_version` = `4.7.2.stable`).
- NOTE: `android/build/` is gitignored (fully generated). After cloning, reinstall it before exporting: extract `<templates>/android_source.zip` into `android/build/`, write `4.7.2.stable` into `android/.build_version`, and add an empty `android/build/.gdignore`.
- Temurin JDK 17.0.11, Android SDK: cmdline-tools latest, platform-tools, `platforms;android-34`, `build-tools;34.0.0` (licenses accepted).
- Editor settings: `export/android/android_sdk_path` → SDK dir. `JAVA_HOME` → JDK 17 at export time.
- Signing: `export/debug.keystore` (gitignored, dev-only). Regenerate: `keytool -genkeypair -keystore export/debug.keystore -storepass android -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 -validity 10950`. Production keystore: create separately, NEVER commit.
- Release keystore passwords must come from env/CI secrets; preset keystore paths are `res://export/...` and excluded from the APK via `exclude_filter`.

## Presets (`export_presets.cfg`)
- `Android` → `export/merge_bloom.apk` (gradle build).
- `Android AAB (Play)` → `export/merge_bloom.aab`.

## Signing notes
- `--export-debug` uses `keystore/debug*` (dev, `export/debug.keystore` + android/androiddebugkey).
- `--export-release` requires `keystore/release*` — preset.0 has none, so release-mode export fails with "Could not find keystore". For Play, add a dedicated release keystore (CI secrets, never commit); preset.1 already has `keystore/release` wired for that cutover.

## Steps (on a machine with Godot + JDK 17 + Android SDK + keystore)
1. Open project in Godot 4.7.2, install Android export templates (matching version).
2. `Project → Install Android Build Template` (for the AdMob plugin step later).
3. Fill signing: DO NOT commit keystores. `export/release.keystore` excluded; pass via env/CI secrets.
4. `Project → Export → Android` → build APK; test on mid-range device (install, offline play, background/resume, 30-min soak).
5. AAB for Play upload (requires owner authorization — never upload without it).

## Status: debug APK EXPORTED & VERIFIED (2026-11-30)
`export/merge_bloom.apk` — 80.7 MB, signed, arm64, all game data packed, no dev files. See QA_REPORT.md. Next: device install + AAB for Play (owner authorization required).
