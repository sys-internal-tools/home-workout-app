# Home Workout — Reverse-Engineering Findings & Clean-Room Blueprint

> Purpose: study the installed "Home Workout" app to design **our own** app in this
> project. Static analysis only. No proprietary code or assets are reused — the
> exercise asset names and plan logic below are a reference for building fresh content.

## 1. Target

| | |
|---|---|
| Package | `com.akashlilhare.homeworkout` (dev: *akashlilhare*) |
| App version | `2.2.55` (versionCode 74) |
| minSdk / targetSdk | 24 / 36 |
| Main activity | `com.akashlilhare.full_workout.MainActivity` (single-Activity) |
| Distribution | Play App Bundle — base + arm64 native split + 7 language splits (bn/en/gu/hi/kn/mr/ta/te) + xxhdpi density split |

Pulled via `adb pull` to `_rev/apk/` (host-installed copy — not the GBox container copy,
which was unreachable on this non-rooted, bootloader-locked Nova Y70).

## 2. Framework — it's a **Flutter** app

Native libs in the arm64 split are the fingerprint:

- `libflutter.so` — Flutter engine
- `libapp.so` — **AOT-compiled Dart** (all app logic lives here; not meaningfully decompilable)
- `librive_native.so` — [Rive](https://rive.app) runtime (vector animations)
- `libdatastore_shared_counter.so` — AndroidX DataStore (local persistence)

**Implication:** the business logic (workout plans, timers, progression rules) is
compiled Dart and cannot be read as source. The *content* (assets) and the *structure*
(screens, SDKs, permissions) are fully visible — that's the useful part, and it tells us
to build our own in Flutter too.

## 3. Third-party SDKs / services (from component + plugin fingerprint)

| Capability | SDK |
|---|---|
| Backend / auth | Firebase (Auth, provider init) |
| Push notifications | Firebase Messaging **+ OneSignal** (incl. HMS path for Huawei) |
| Ads | Google Mobile Ads (AdMob) |
| In-app purchases | Play Billing **+ Amazon IAP** (`com.amazon.device.iap`) |
| Scheduled reminders | AndroidX WorkManager + `RECEIVE_BOOT_COMPLETED` |
| Local storage | DataStore (preferences) |
| Animations | Rive + Flare (`awesome_dialog`) |
| Misc plugins | share_plus, flutter_email_sender, flutter_emoji_feedback (rating), flutter_inappwebview, fluttertoast, wakelock_plus, local_auth (biometric) |

## 4. Permissions → capabilities

`INTERNET`, `ACCESS_NETWORK_STATE` · `POST_NOTIFICATIONS`, `VIBRATE`, `WAKE_LOCK`
(workout timer runs screen-on) · `RECEIVE_BOOT_COMPLETED` + `FOREGROUND_SERVICE`
(reminders survive reboot) · `USE_BIOMETRIC`/`USE_FINGERPRINT` (app lock) ·
`com.android.vending.BILLING` + AD_ID + ADSERVICES (ads + subscription) · a large set of
launcher **badge** permissions (Samsung/HTC/Huawei/Oppo/Sony) for unread-count badges.

## 5. Content model (all visible in `assets/flutter_assets/assets/`)

| Folder | Count | Meaning |
|---|---|---|
| `all-workouts` | **84** | Exercise animations: `.gif` = movement, `.png` = static holds/stretches |
| `other` | 31 | Misc UI illustrations |
| `icons` | 24 | UI icons |
| `profile_images` | 19 | Avatar options |
| `explore_image` | 18 | "Explore" tab content cards |
| `home_cover` | 15 | Home-screen plan covers |
| `subscription_icon` | 6 | Paywall feature icons |
| `workout_list_cover` | 5 | Category covers |
| `blog` | 4 | In-app articles |
| `sound` | 4 | `countdown`, `3_sec_countdown`, `achievement`, `whistle` timer cues |
| `onboarding` | 3 | First-run screens |

**Exercise catalog (84):** push-up variants (knee, incline, decline, diamond, wide, wall,
staggered, Hindu, pike, plyometric, triceps), planks (elbow, side L/R, diagonal, walking,
plank-up), squats (sumo, jumping, lateral, pulse, curtsy lunge, walking lunge), core
(crunches, reverse crunches, russian twist, V-ups, flutter kicks, wipers, mountain
climbers), glutes (butt bridge, fire hydrant L/R, bottom leg lift L/R), arms (arm circles,
scissors, curls), cardio (burpee, jumping jacks, skipping, punches, spider-man), and a full
stretch/mobility set (cat-cow, cobra, child's pose, calf/quad/triceps/shoulder stretches,
seated twists, thread-the-needle). Full filename list captured in analysis output.

Screen inventory implied by assets: **Onboarding → Home (plan covers) → Explore (cards +
blog) → Workout list (categories) → Exercise player (gif + timer + sound) → Subscription
paywall → Profile (avatars, app-lock)**.

### Not extractable
The exact **plan composition** (which exercises per routine, rep/second counts, rest
intervals, difficulty progression) is hardcoded in compiled Dart (`libapp.so`). It is not
recoverable as data and should be authored fresh — see below.

## 6. Clean-room blueprint for OUR app

**Stack:** Flutter (matches the proven approach; one codebase, good animation support).

**Suggested data schema (author our own content):**
```
Exercise   { id, name, type: reps|time, animationAsset, muscleGroup, instructions[] }
WorkoutDay { id, title, level: beginner|intermediate|advanced, bodyFocus,
             blocks: [ { exerciseId, durationSec | reps, restSec } ] }
Plan       { id, title, coverImage, days: [WorkoutDay], weeks }
Progress   { dateISO, planId, dayId, completed, caloriesEst, durationSec }  // DataStore/SQLite
Settings   { reminders[], soundOn, vibrateOn, units, appLock }
```

**MVP screens:** onboarding → home (plans) → day detail → **exercise player** (animation +
countdown + rest screen + audio cues) → completion/summary → history → settings/reminders.

**Phase it:**
1. Local-only MVP: plans + player + progress (DataStore or SQLite). No account needed.
2. Reminders via WorkManager + notifications.
3. Optional later: Firebase sync, paywall, ads.

**Content to create ourselves:** our own exercise animations (or license a set), our own
plan definitions, our own copy/illustrations. Nothing from the target ships in our app.

---
*Artifacts: `_rev/apk/*.apk` (pulled APKs). Device: MGA-L29 over adb/usbipd.*
