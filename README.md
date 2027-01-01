# Aurelia

> *A little world of your own thoughts.*

**Aurelia** is an Android-only, 100% local-first personal knowledge archive, journal, and handwritten note digitiser built with Flutter and Dart. All notes, scanned pages, custom backgrounds, fonts, connections, and backups stay privately on your Android device—with no cloud services, no accounts, no analytics, and full airplane-mode support.

## Features

- **Cottagecore Visual Identity & Theme Studio**: Built-in **Cottagecore**, **Dark Cottagecore**, **Vintage Library**, and **Minimalist Paper** themes, plus a custom theme studio with colour customisation, typography, and custom background images.
- **Journal & Memory Fragments**: Rich note-taking with immediate memory-fragment capture, **mandatory debounced autosave** (no Save button), crash-safe draft recovery, cursor/scroll preservation, and revision history checkpoints.
- **Individual Note Backgrounds**: Place personal photographs from Gallery, Camera, or Aurelia's local image collection behind any note (`Full Note` or `Journal Page` mode) with opacity, blur, brightness, saturation, scale, readability veil, and manual text-colour overrides.
- **Expanded Licensed Font Library**: 21 freely licensed (SIL OFL 1.1 / Apache 2.0) fonts across Classic Serif (including **Liberation Serif**), Modern Sans, Handwritten, Decorative, Vintage, and **Retro Horror**—with independent per-note title & body typography.
- **Create Wallpaper**: Transform any note into a high-resolution Android portrait wallpaper (`9:16`, `9:19.5`, `9:20`) with 6 presets (`Minimal`, `Journal`, `Typography`, `Cottagecore`, `Photograph`, `Custom`), local PNG export, and native Android `WallpaperManager` support (Home screen, Lock screen, or Both).
- **Connections & Knowledge Graph**: Bidirectional note linking, backlinks, convertible marginal annotations, local keyword-overlap suggestions, and an interactive zoomable knowledge graph.
- **Handwritten Note Scanner**: Camera/gallery/document import, offline page boundary detection, auto-crop, shadow reduction, contrast enhancement, sharpening, layout block segmentation, and permanent original image preservation.
- **Echoes & Time Capsules**: Local memory resurfacing and scheduled Time Capsules with offline Android notifications.
- **Fast Local Search & Encrypted Backups**: SQLite FTS5 full-text search across the entire archive and passphrase-encrypted local `.mrgbak` backups with HMAC-SHA256 verification.

## Building the Android APK

### Option 1: GitHub Actions (Automatic)
Every push to `main` triggers the **Build Android APK** workflow in `.github/workflows/build-apk.yml`. Open the **Actions** tab in this repository, click the latest run, and download the **`aurelia-release-apk`** artifact.

### Option 2: Build Locally
```bash
flutter pub get
flutter test
flutter build apk --release
```
The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

## License & Font Attribution
See [`assets/fonts/LICENSES.md`](assets/fonts/LICENSES.md) for font licensing details (SIL OFL 1.1 & Apache 2.0).
