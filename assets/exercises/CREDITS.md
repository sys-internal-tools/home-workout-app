# Exercise animation credits

The animated exercise demonstrations in this folder (`<id>.png`, which are 2-frame
animated GIFs — Flutter detects the format from the bytes) are built from:

**free-exercise-db** — https://github.com/yuhonas/free-exercise-db
License: **The Unlicense** (public domain). No attribution required; credited here as
good practice.

Each exercise's start/end demonstration photos were downloaded, resized to 460px,
and composed into a looping 2-frame GIF. `side_plank_r` is the left-side image
mirrored horizontally.

## Exercise → source mapping

| App exercise | free-exercise-db entry | Note |
|---|---|---|
| March in Place | Trail Running/Walking | substitute (no "march" in DB) |
| Jumping Jacks | Rocket Jump | substitute (no jumping jacks in DB) |
| High Knees | Knee Tuck Jump | substitute |
| Mountain Climbers | Mountain Climbers | direct |
| Bodyweight Squats | Bodyweight Squat | direct |
| Alternating Lunges | Bodyweight Walking Lunge | direct |
| Glute Bridge | Butt Lift (Bridge) | direct |
| Push-Ups | Pushups | direct |
| Knee Push-Ups | Incline Push-Up | substitute (easier push-up variant) |
| Crunches | Crunches | direct |
| Forearm Plank | Plank | direct |
| Side Plank (L/R) | Side Bridge | direct (R mirrored) |
| Child's Pose | Child's Pose | direct |
| Standing Hamstring Stretch | Standing Hamstring and Calf Stretch | direct |

The four substitutes are the closest bodyweight moves available in this gym-oriented
DB. To replace any with a more exact demonstration, drop a new image or animated GIF
at `assets/exercises/<id>.png` (same name) and rebuild.
