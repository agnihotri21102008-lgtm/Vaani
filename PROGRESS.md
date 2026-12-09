# Vaani — Implementation Progress

Checklist tracking PRD P0 requirements, iOS 26 Liquid Glass design spec, and MVP acceptance criteria.

## Infrastructure & Setup
- [x] Git repository initialized and synced to `agnihotri21102008-lgtm/Vaani`
- [x] GitHub Codespace `vaani-builder` provisioned (`standardLinux32gb`)
- [x] Flutter stable (3.50.2) & Android SDK (API 35/36, NDK 27) installed in Codespace
- [x] `LICENSE` (GPL-3.0-or-later), `DECISIONS.md`, `PROGRESS.md`, `pubspec.yaml` with pinned pub.dev versions
- [x] Android project scaffold (`minSdk 26`, `arm64-v8a` primary, Impeller enabled, permissions, MediaStore export)

## Design System & AppGlass (`lib/core/glass/` & `lib/core/theme/`)
- [x] Visual tokens (Light & Dark palettes, continuous superellipse corners, 4-pt grid, 20 px margins, Inter typography)
- [x] `AppGlass` thin wrapper isolating all `liquid_glass_widgets` imports
- [x] Three glass tiers (`Premium` / `Standard` / `Solid`) + auto-detection + Settings override (`Auto` / `Reduced` / `Off`)
- [x] OS accessibility compliance (`Reduce Transparency` / `Increase Contrast` -> Solid; `Reduce Motion` -> fade transitions)
- [x] Haptics (light impact on tab/toggle, medium impact on generation complete)

## Core Services (`lib/data/` & `lib/services/`)
- [x] Drift SQLite schema (`VoicesTable`, `ClipsTable`, `PreferencesTable`)
- [x] Curated Piper voice catalog (`en_US`, `en_GB`, `hi_IN`, `ml_IN`, `ne_NP`, multi-speaker `vctk` / `libritts_r`) with SHA-256 checksums
- [x] Resumable voice downloader (`dio` HTTP Range resume, `.part` tracking, SHA-256 verification, `.tar.bz2` extraction, Wi-Fi-only enforcement, storage tracking)
- [x] Background isolate TTS engine (`sherpa_onnx` + `piper_phonemize`, sentence-level chunking, cancel & memory release, speed 0.5x-2.0x, multi-speaker `sid`, progress stream)
- [x] Incremental WAV merger & 16-bit PCM WAV exporter + `share_plus` + MediaStore/SAF save
- [x] `just_audio` gapless chunk queue player service (starts playing after first chunk ready, seek, back/forward 10s, replay, speed)

## P0 Screens & Flows (`lib/features/`)
- [x] F-10: Onboarding (3 pages max, default voice selection & resumable download)
- [x] F-01 / F-04 / F-05 / F-06: Generate screen (multiline input, paste/clear, 20,000 char counter, glass voice chip -> morphing voice sheet, speaker selector, 0.5x-2.0x speed slider with 1.0x detent, morphing Generate button, waveform + duration + morphing Share menu)
- [x] F-02 / F-03: Voices screen (search, glass language filter, storage summary, opaque voice cards with licence badge, preview, download/pause/resume/delete ring)
- [x] F-08: Library screen (opaque clip list, search bar, swipe actions share/delete, long-press glass context menu, rename, regenerate, tap to load mini-player)
- [x] Floating glass mini-player pill + morphing Player sheet (voice accent gradient, glass scrubber, play/pause, -10s/+10s, speed, drag-down dismiss)
- [x] F-09: Settings screen (inset-grouped opaque lists, Appearance theme + glass effects, Voices & Storage, Downloads Wi-Fi-only, About & Licences / voice credits)

## Verification & Release Build
- [ ] `dart run build_runner build` clean
- [ ] `flutter analyze` zero errors and zero warnings
- [ ] Unit & widget tests passing
- [ ] `flutter build apk --release` (arm64) succeeds and verified under 40 MB
