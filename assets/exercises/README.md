# Exercise media

Each exercise loads its media from `assets/exercises/<id>.png` by convention
(see `Exercise.assetPath` in `lib/models/exercise.dart`).

The `<id>` values come from `lib/data/seed_data.dart`, e.g.:
`jumping_jacks`, `squats`, `push_ups`, `plank`, `glute_bridge`, `childs_pose`, …

The files currently here are **auto-generated placeholders**. To use real media:

1. Replace a placeholder with your own image or animated GIF, keeping the same
   filename (e.g. `jumping_jacks.png`). Flutter detects the format from the file
   bytes, so an animated GIF saved as `jumping_jacks.png` will animate fine — or
   rename it to `.gif` and set `animationAsset` on that exercise to override.
2. Keep the directory declared under `flutter: assets:` in `pubspec.yaml`
   (already done).
3. `flutter pub get` isn't needed for content changes to a declared directory —
   just hot-restart.

Create your own media or use properly licensed assets. Do not copy media from
other apps.
