# Home Workout (Flutter)

A clean-room, no-equipment home workout app. Original implementation — designed
from a feature study of an existing app (see `_rev/FINDINGS.md`), with its own
content, data model, and code.

## Features (MVP)

- Onboarding → Home with workout plans
- Plans → days → exercise detail
- **Exercise player**: timed countdowns, rep tracking, rest screens, haptic cues,
  keep-awake during a session
- Workout history + totals (persisted locally via `shared_preferences`)
- Settings: sound/vibration toggles

## Architecture

```
lib/
  main.dart                 app entry (loads AppState, then runApp)
  app.dart                  MaterialApp + onboarding/home gate
  theme/app_theme.dart      Material 3 light/dark
  models/                   Exercise, Block, WorkoutDay, Plan, ProgressEntry
  data/seed_data.dart       original exercise library + plans
  services/                 ProgressRepository (shared_preferences)
  state/app_state.dart      ChangeNotifier (plans, history, settings)
  screens/                  onboarding, home, day_detail, exercise_player,
                            summary, history, settings
```

State: `provider` + `ChangeNotifier`. Persistence: `shared_preferences`.

## Setup & run

This repo ships `pubspec.yaml` + `lib/` only. Generate the native platform
folders once, then run:

```bash
# 1. Install Flutter if needed:  https://docs.flutter.dev/get-started/install
flutter --version

# 2. From the project root, generate the Android (and/or iOS) runner.
#    This only adds platform folders; it won't touch lib/ or pubspec.yaml.
flutter create --platforms=android,ios .

# 3. Fetch dependencies
flutter pub get

# 4. Run on the connected device (the Huawei over adb/usbipd, in this setup)
flutter devices
flutter run
```

If the device isn't listed, re-attach USB passthrough from Windows PowerShell
(admin): `usbipd attach --wsl --busid 1-5`, then `adb devices`.

## Next steps (from the blueprint)

1. **Add real exercise media** under `assets/exercises/`, uncomment the `assets:`
   block in `pubspec.yaml`, set `Exercise.animationAsset`, and render
   `Image.asset(...)` in `_AnimationBox` (lib/screens/exercise_player_screen.dart).
2. **Sound cues**: add `audioplayers`, drop files in `assets/sound/`, play on
   countdown/completion (gated by the existing `soundOn` setting).
3. **Reminders**: `flutter_local_notifications` + WorkManager-style scheduling.
4. **Later / optional**: accounts + cloud sync (Firebase), paywall, ads.
