# Home Workout (com.akashlilhare.homeworkout) — start-to-finish walkthrough

Captured live on the Huawei MGA-L29 (screencap + tap navigation), to inform our
own workout UX. Structure only — no assets or code copied.

## Screen-by-screen

1. **Home**
   - Top bar: "HOME WORKOUT" + GOLD (premium) pill.
   - **Week Goal** card (blue): weekly target `0/3`, a row of 7 day-circles (M–S)
     with dates, today highlighted — a streak/consistency tracker.
   - Workout plans grouped by body part (e.g. "Chest Workout"), each as a
     photo-background card with **difficulty bolts** (1–3), title, and
     `13 Min • 11 Workout`. Tiers: Beginner / Intermediate / Advance.
   - Bottom nav: Home · Explore · Report · Blog · Profile.

2. **Plan detail**
   - Hero image + title, back arrow.
   - Stats row: **Time** / **Exercise** (count) / **Level**, each with an icon.
   - Exercise list: flat-illustration thumbnail + name + target (`30 Sec` or `X 14`).
   - Primary **Start Workout** button pinned at the bottom.

3. **Get Ready (prepare)** — shown before the first exercise
   - Large animated figure on a **white** stage.
   - "Ready to go!" + exercise name, an **animated circular countdown ring** (≈6s)
     with **Skip**. Side controls: steps list, video tutorial, sound, help.

4. **Exercise (active)**
   - White animation stage; **smooth multi-frame** character animation.
   - Thin **overall-progress bar** across the whole workout.
   - `1 of 11`, exercise name, then either a big **countdown** (timed) or **`X 14`**
     (reps). **Done** button. **Pause | Skip** at the bottom.

5. **Rest** — between exercises
   - Full **blue** screen. Top shows the **next** exercise's animation + name + target
     (`Next 1 / 11`). Big **Rest** countdown. **+20 sec** and **Skip**.

6. **Completion → History**
   - Logs the session to a calendar History view with a "Workout summary" card:
     plan name, date/time, **duration** and **calories** (e.g. `02:23 Min · 42.90 Cal`).

## What makes it feel smooth (and what we adopted)

| Reference pattern | Our implementation |
|---|---|
| "Get Ready" prepare countdown before exercises | Added `getReady` phase (5s), circular ring + Skip |
| Animated circular countdown rings | New `CircularCountdown` widget (tweened ring) |
| Rest screen previews the **next** exercise | `_RestPanel`: next name + target + its animation |
| `+20 sec` / Skip on rest | Added both |
| Pause / Resume | Added (timer gating + pause label) |
| Overall progress bar | `LinearProgressIndicator` in the top bar |
| Clean white animation stage | White stage behind `ExerciseImage` |
| Smooth character animation | Cross-dissolve GIFs (8-frame morph) — best achievable from the 2-frame public-domain source |
| Distinct rest colour | Blue (colorScheme.primary) rest panel |

## Not adopted (yet)
Side controls (video tutorial, steps, sound), weekly-goal streak card, difficulty
tiers per body part, calories in history, premium/GOLD paywall. These are future
polish; the animation smoothness and player flow were the priority.
