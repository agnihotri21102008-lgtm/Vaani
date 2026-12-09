# Vaani — Offline Voice Generator

Product Requirements Document · v1.0 · 9 December 2026

Working title: Vaani. Platform: Flutter (Android first, iOS from the same codebase). Design language: Apple iOS 26 Liquid Glass.

## 1. Overview

Vaani is a free, fully offline text-to-speech app. The user types or pastes text, picks a voice, and generates natural-sounding speech on the device using Piper voices running on the sherpa-onnx runtime. There is no server, no account and no usage cap, so running costs stay at zero no matter how many people use it.

**Goals**

- Zero recurring infrastructure cost: all synthesis happens on-device.
- Fast, natural speech with a simple generate → play → save/share flow.
- A premium interface that follows iOS 26 Liquid Glass and looks the same on Android and iOS.
- Small install size: voices are downloaded on demand, not bundled.

**Non-goals for v1**

- Voice cloning, cloud sync, accounts, speech-to-text, subtitle/video export, full SSML support, monetisation.

**Target users**

- Content creators who need quick voiceovers.
- Students who want notes read aloud.
- Accessibility users who need a reliable offline reader.
- Indian users who want Hindi and Indian-English voices (subject to voice availability, see Open Questions).

## 2. Tech Stack and Decisions

| Area | Decision | Reason |
| --- | --- | --- |
| Framework | Flutter (latest stable at kickoff), Dart 3 | Single codebase; renders its own pixels, so glass looks identical on both platforms |
| TTS runtime | `sherpa_onnx` Flutter package with Piper VITS models | Fully offline, supports Android and iOS, loads Piper voices directly |
| Voice files | Each voice = `.onnx` model + `tokens.txt` + shared `espeak-ng-data` | Required by Piper models in sherpa-onnx |
| UI material | `liquid_glass_widgets` (shader-based glass, `GlassScaffold`, `GlassAppBar`, `GlassTabBar`) | Active package, MIT licence, built for iOS 26 style, works on Impeller on Android and iOS |
| State management | Riverpod | Testable, minimal boilerplate |
| Local database | drift (SQLite) | History and voice registry |
| Downloads | dio with resume and checksum verification | Voice files are large; downloads must survive interruptions |
| Playback | just\_audio | Gapless queue of generated chunks |
| Sharing and saving | share\_plus, MediaStore / Storage Access Framework (Android), share sheet (iOS) | Standard, permission-light |
| Background work | Dart isolate for synthesis; foreground service for long jobs (P1) | Keeps UI at full frame rate |

Package versions are pinned at project kickoff after checking pub.dev. All glass usage goes through one thin wrapper layer (`AppGlass`) so the glass package can be swapped (for example to `liquid_glass_easy` or `g1455`) by changing a single module.

## 3. Functional Requirements

Priority: P0 = must ship in MVP, P1 = v1.1, P2 = later.

| ID | Requirement | Priority |
| --- | --- | --- |
| F-01 | Multiline text input with paste, clear, character counter and a 20,000-character limit | P0 |
| F-02 | Voice picker showing installed and available voices, language filter, and a short preview clip | P0 |
| F-03 | Voice download manager: progress, pause/resume, delete, storage usage, Wi-Fi-only toggle, integrity check | P0 |
| F-04 | Synthesis: sentence-level chunking, background isolate, cancel, progress, speed 0.5×–2.0×, speaker selector for multi-speaker voices | P0 |
| F-05 | Playback starts after the first chunk is ready; play/pause, seek, replay | P0 |
| F-06 | Export as WAV and share to other apps | P0 |
| F-07 | Export as MP3 or OGG | P1 |
| F-08 | Library of generated clips (title from first words, voice, duration, date), search, rename, delete, regenerate | P0 |
| F-09 | Settings: theme (System / Light / Dark), glass effects (Auto / Reduced / Off), default voice, Wi-Fi-only downloads, storage manager, licences and voice credits | P0 |
| F-10 | First-run onboarding that downloads one default voice (about 50 MB for a medium-quality voice) | P0 |
| F-11 | Import a .txt file; receive shared text from other apps | P1 |
| F-12 | Text normalisation for numbers, dates, currency and abbreviations | P1 |
| F-13 | Background playback with media notification and lock-screen controls | P1 |
| F-14 | Hindi UI localisation | P1 |

## 4. Design Specification: iOS 26 Liquid Glass

### 4.1 Principles

1. **Glass is for the control layer only.** Navigation bars, tab bar, floating controls and sheets use glass. Content such as cards, lists and text stays opaque. This matches how iOS 26 applies the material.
2. **Give the glass something to bend.** Glass over a flat colour looks dead. The Generate and Player screens sit on a soft, slow, low-contrast gradient field so floating chrome has colour to refract. The gradient is static or driven by scroll parallax, never a heavy animation.
3. **Identical on every platform.** All chrome is rendered by Flutter. No platform-native widgets are used for navigation or controls.
4. **Liquid motion.** Buttons morph into menus and sheets, controls flex slightly under the finger, and transitions use springs instead of linear curves.
5. **Legibility first.** Text never sits on thin glass without enough tint. Contrast stays at WCAG AA (4.5:1) or better, and glass bars flip icon and label colour automatically based on the content behind them.

### 4.2 Navigation and Layout

- Root: `GlassScaffold` with a floating glass tab bar at the bottom. Tabs: **Generate**, **Voices**, **Library**.
- Settings opens from a glass icon button in the top app bar and pushes a full-screen route.
- A floating glass mini-player pill sits above the tab bar whenever a clip is loaded. Tapping it expands to the full player sheet with a morph transition.

### 4.3 Screens

**Generate**

- Glass app bar with the app title on the left and a settings button on the right.
- Opaque text card with a multiline field and a character counter.
- Glass voice chip showing the current voice and language. Tapping it morphs into the voice sheet.
- Glass speed slider from 0.5× to 2.0× with a detent at 1.0×.
- Primary **Generate** button: a large capsule with an accent-tinted glass finish. While synthesising it morphs into a progress ring, and when finished it morphs into the play/pause control.
- Result row with a simple amplitude waveform, the duration, and a Share button that morphs into a glass menu with Save as WAV and Share.

**Voices**

- Search field and glass segmented control for language filters.
- Storage summary at the top.
- Opaque voice cards: name, language, quality tier, size, licence badge, preview button, and a Download / Installed state. Download progress is shown as a ring on the button.

**Library**

- Opaque list of clips with swipe actions (share, delete) and a long-press glass context menu.
- Collapsing glass search bar in the app bar.
- Tapping a clip loads it in the mini-player.

**Player sheet**

- Gradient background derived from the voice’s accent colour.
- Glass scrubber, play/pause, back 10 s, forward 10 s, speed control.
- Drag down to dismiss, collapsing back into the mini-player with a liquid morph.

**Settings**

- Inset-grouped opaque lists (solid surface style). Glass is used only on the app bar.
- Sections: Appearance, Voices and Storage, Downloads, About and Licences.

**Onboarding (max three pages)**

1. What Vaani does (works fully offline).
2. Pick and download a default voice.
3. Ready. One glass panel and one glass call-to-action per page.

### 4.4 Visual Tokens

| Token | Light | Dark |
| --- | --- | --- |
| Background | #F2F2F7 | #0B0B10 |
| Card surface | #FFFFFF | #1C1C21 |
| Primary text | #111114 | #F5F5F7 |
| Secondary text | #6B6B76 | #A0A0AB |
| Accent | #7B61FF | #8F7BFF |
| Success | #2FBF71 | #2FBF71 |
| Error | #E5484D | #FF6369 |

- **Corners:** continuous (superellipse) corners. Cards 28, chips 22, sheets 32 at the top, buttons and tab bar fully capsule-shaped.
- **Typography:** Inter (bundled, open licence) as a close match to SF Pro on both platforms. Large title 34 Bold, Title 22 Semibold, Body 17 Regular, Callout 15, Caption 13.
- **Spacing:** 4-point grid, 20 px page margins.
- **Glass finish:** regular finish for bars, clear finish for overlays over colourful areas, accent tint on the primary button only.
- **Icons:** rounded line icons in the style of SF Symbols, from a permissively licensed set.
- **Haptics:** light impact on tab change and toggles, medium impact when generation completes.

### 4.5 Motion

- Tab switch: content cross-fades while the glass selection pill slides on a spring.
- Morph transitions: Share button to menu, voice chip to voice sheet, mini-player to full player, Generate button to progress ring to play control.
- Press feedback: slight scale-down and glass flex on touch, spring release.
- When the OS Reduce Motion setting is on, morphs are replaced with simple fades.

### 4.6 Performance and Fallbacks

- Show at most three to four glass surfaces at once (tab bar, app bar, mini-player, one control cluster). No glass inside scrolling list items. Group adjacent glass surfaces so the backdrop is read once.
- Three glass tiers chosen automatically by device capability and measured frame time:
  - **Premium:** Impeller with full shader refraction.
  - **Standard:** lightweight shader.
  - **Solid:** opaque tinted surfaces with no glass.
- Settings → Appearance → Glass effects lets the user force Auto, Reduced or Off.
- The OS Reduce Transparency and Increase Contrast settings force the Solid tier.
- UI target is 60 fps on mid-range devices and 120 fps where the display supports it. Impeller must be enabled in the Android build for the Premium tier.

## 5. Non-Functional Requirements

The numbers below are targets to be validated on a reference mid-range Android device during the technical spike.

| Area | Target |
| --- | --- |
| First audio | Within about 2 seconds for a typical one-sentence input |
| Cold start | Under 2 seconds after first run |
| Install size | Under 40 MB without voices |
| Peak memory | Under 400 MB with one medium voice loaded |
| Offline | Every feature except voice download works without internet |
| Privacy | No accounts, no analytics in v1, text never leaves the device; the only network use is downloading voices |
| Platforms | Android 8.0+ (arm64 primary); iOS 15+ from the same codebase |
| Accessibility | TalkBack and VoiceOver labels, 48 dp touch targets, scalable text, AA contrast |
| Errors | Friendly handling for low storage, interrupted downloads, corrupt model files and out-of-memory |

## 6. Licensing and Compliance

- Piper voices need `espeak-ng-data`, which is GPL. The app is therefore released under GPL-3.0-or-later with its source public, and the in-app Licences screen lists all components.
- Every voice has its own model card. The voice detail screen shows its licence, and voices with unsuitable terms are not offered in the catalogue.
- Voice files are downloaded from their original hosts and are not re-hosted without checking the licence.
- Inter font is under an open licence and the glass package is MIT. Confirm each dependency’s licence again at release time.
- This section is a product requirement, not legal advice. Get a proper review before any monetisation.

## 7. Milestones

| Phase | Scope | Exit criteria |
| --- | --- | --- |
| M0 Spike | sherpa\_onnx generating speech from one Piper voice on Android in a background isolate; glass scaffold demo with tab bar and app bar | Speed and memory measured on the reference device; frame times acceptable with glass on |
| M1 MVP | All P0 requirements, Android | A new user can install, download a voice, generate, play, save and share offline |
| M2 Polish | Full motion spec, glass tiers and fallbacks, accessibility pass, error states | Meets the non-functional targets |
| M3 v1.1 | P1 items including MP3 export, background playback, Hindi UI, iOS release | Feature-complete v1.1 |

## 8. Acceptance Criteria (MVP)

1. Fresh install, no internet after the first voice download: the user can generate and play speech for a 500-character text.
2. Speed slider changes audible speed on the next generation.
3. Cancelling a generation stops processing and releases memory.
4. WAV export opens correctly in a standard audio player.
5. Killing the app mid-download and reopening resumes the download without re-downloading completed bytes.
6. With Glass effects set to Off, the app is fully usable and visually consistent.
7. With Reduce Transparency on, no glass is rendered.
8. Library persists clips across app restarts.

## 9. Risks and Mitigations

| Risk | Mitigation |
| --- | --- |
| Glass is expensive on low-end Android GPUs | Three glass tiers, auto-detection, user override, glass limited to the control layer |
| Glass packages are young and change quickly | Pin versions and wrap everything in `AppGlass` so the package can be replaced in one module |
| GPL obligations from espeak-ng | Open-source the app from day one |
| Hindi or Indian-English voices may be limited or low quality | Verify in the M0 spike; fall back to other models supported by sherpa-onnx if needed |
| Large voice files hurt first-run experience | One default voice at onboarding, Wi-Fi-only option, resumable downloads |
| Android may kill long synthesis jobs in the background | Foreground service for long text (P1), chunked output saved incrementally |

## 10. Open Questions and Assumptions

1. Final app name (Vaani is a placeholder).
2. Which Hindi and Indian-English voices are available and acceptable in quality.
3. Confirm the GPL open-source release plan versus any alternative.
4. Android-first release, then iOS, or both together.
5. If MP3 export is added, which encoder to use and its licence implications.
