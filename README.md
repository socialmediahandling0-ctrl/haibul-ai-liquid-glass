# Haibul-AI
Haibul AI – A futuristic AI Super Assistant platform featuring Maya, Jarvis, Ultron and Haibul, with Liquid Glass UI, advanced AI, voice control, smart automation and future-ready Android features.

## Next-Generation Liquid Glass Redesign (Flutter)

### Key Highlights
- **Liquid Glass Design System**: Translucent frosted surfaces (`BackdropFilter`), specular top reflections, diagonal glowing gradient borders, and deep-space nebula parallax backdrop.
- **Hero AI Orb Centerpiece**: Native Flutter `CustomPainter` pseudo-3D projected orb with depth-sorted orbital glass rings, orbiting light particles, interactive tap shockwave, and **Idle / Listening / Thinking** visual states.
- **4 Unique Assistants** (each with its own animated emblem and dedicated chat screen):
  - **MAYA AI** — Personal Intelligence (cyan & violet constellation)
  - **JARVIS AI** — Advanced Voice Assistant (electric blue waveform visual)
  - **ULTRON AI** — Advanced Intelligence (crimson & obsidian hex-reactor)
  - **HAIBUL AI** — Flagship Personal AI (blue & violet prism core)
- **Floating Liquid Glass Navigation**: Animated pill capsule for **Home**, **Assistants**, **History**, and **Settings**.
- **Performance Mode**: Toggle in Settings to lower blur radius and particle density on 8 GB RAM Android devices.
- **Honest Local-Only Mode**: No hardcoded API keys and no fabricated AI replies. Draft prompts are saved in local session history until you connect an AI backend.
- **Offline-Ready Web & Android Assets**: Locally bundled `Roboto` font weights (`assets/fonts/`) and local CanvasKit loader (`web/flutter_bootstrap.js`).

## Download Test APK
Every push to `main` runs `.github/workflows/build-apk.yml` to run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` (debug-signed for test installs):
- Download `app-release.apk` directly from the **Releases** tab (or from the **Actions → Build HAIBUL AI Android APK** artifact).

## Run Locally
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
To build an installable test APK locally:
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`
