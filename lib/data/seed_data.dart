import '../models/exercise.dart';
import '../models/workout_day.dart';
import '../models/plan.dart';

/// Original seed content for the MVP. Exercise names are generic/common; the
/// plan compositions here are our own. Replace Exercise.animationAsset values
/// with your own media when ready.
class SeedData {
  // ---- Exercise library ----
  static const marchInPlace = Exercise(
    id: 'march', name: 'March in Place', measure: MeasureType.time, muscleGroup: 'Warm-up',
    instructions: ['Lift your knees to hip height, one at a time.', 'Swing the opposite arm naturally.'],
  );
  static const jumpingJacks = Exercise(
    id: 'jumping_jacks', name: 'Jumping Jacks', measure: MeasureType.time, muscleGroup: 'Cardio',
    instructions: ['Feet together, arms at your sides.', 'Jump feet wide while raising arms overhead.', 'Jump back to start. Keep a steady rhythm.'],
  );
  static const highKnees = Exercise(
    id: 'high_knees', name: 'High Knees', measure: MeasureType.time, muscleGroup: 'Cardio',
    instructions: ['Run in place, driving knees to hip height.', 'Stay light on the balls of your feet.'],
  );
  static const mountainClimbers = Exercise(
    id: 'mountain_climbers', name: 'Mountain Climbers', measure: MeasureType.time, muscleGroup: 'Cardio',
    instructions: ['Start in a high plank.', 'Drive your knees toward your chest one at a time, quickly.'],
  );
  static const squats = Exercise(
    id: 'squats', name: 'Bodyweight Squats', measure: MeasureType.reps, muscleGroup: 'Legs',
    instructions: ['Feet shoulder-width apart.', 'Sit your hips back and down until thighs are parallel.', 'Drive through your heels to stand.'],
  );
  static const lunges = Exercise(
    id: 'lunges', name: 'Alternating Lunges', measure: MeasureType.reps, muscleGroup: 'Legs',
    instructions: ['Step forward and lower your back knee toward the floor.', 'Push back to standing and alternate legs.'],
  );
  static const gluteBridge = Exercise(
    id: 'glute_bridge', name: 'Glute Bridge', measure: MeasureType.reps, muscleGroup: 'Glutes',
    instructions: ['Lie on your back, knees bent, feet flat.', 'Drive your hips up and squeeze your glutes.', 'Lower with control.'],
  );
  static const pushUps = Exercise(
    id: 'push_ups', name: 'Push-Ups', measure: MeasureType.reps, muscleGroup: 'Chest',
    instructions: ['Hands under shoulders, body in a straight line.', 'Lower your chest toward the floor.', 'Press back up.'],
  );
  static const kneePushUps = Exercise(
    id: 'knee_push_ups', name: 'Knee Push-Ups', measure: MeasureType.reps, muscleGroup: 'Chest',
    instructions: ['Start on your knees, hands under shoulders.', 'Keep a straight line from knees to head as you lower and press.'],
  );
  static const crunches = Exercise(
    id: 'crunches', name: 'Crunches', measure: MeasureType.reps, muscleGroup: 'Core',
    instructions: ['Lie on your back, knees bent.', 'Curl your shoulders off the floor.', 'Lower with control.'],
  );
  static const plank = Exercise(
    id: 'plank', name: 'Forearm Plank', measure: MeasureType.time, muscleGroup: 'Core',
    instructions: ['Forearms down, elbows under shoulders.', 'Hold a straight line and brace your core.', "Don't let your hips sag."],
  );
  static const sidePlankL = Exercise(
    id: 'side_plank_l', name: 'Side Plank (Left)', measure: MeasureType.time, muscleGroup: 'Core',
    instructions: ['Lie on your left side, forearm under your shoulder.', 'Lift your hips into a straight line and hold.'],
  );
  static const sidePlankR = Exercise(
    id: 'side_plank_r', name: 'Side Plank (Right)', measure: MeasureType.time, muscleGroup: 'Core',
    instructions: ['Lie on your right side, forearm under your shoulder.', 'Lift your hips into a straight line and hold.'],
  );
  static const childsPose = Exercise(
    id: 'childs_pose', name: "Child's Pose", measure: MeasureType.time, muscleGroup: 'Stretch',
    instructions: ['Kneel and sit back on your heels.', 'Reach your arms forward and relax your chest toward the floor.'],
  );
  static const hamstringStretch = Exercise(
    id: 'hamstring_stretch', name: 'Standing Hamstring Stretch', measure: MeasureType.time, muscleGroup: 'Stretch',
    instructions: ['Hinge at your hips and reach toward your toes.', 'Keep a slight bend in your knees.'],
  );

  // ---- Plans ----
  static const List<Plan> plans = [
    Plan(
      id: 'beginner_full_body',
      title: 'Beginner Full Body',
      subtitle: '3 days · no equipment',
      days: [
        const WorkoutDay(
          id: 'bfb_d1', title: 'Day 1 · Full Body', level: Level.beginner, bodyFocus: 'Full body',
          blocks: [
            Block(exercise: marchInPlace, value: 30, restSec: 10),
            Block(exercise: jumpingJacks, value: 30, restSec: 15),
            Block(exercise: squats, value: 12, restSec: 20),
            Block(exercise: kneePushUps, value: 8, restSec: 20),
            Block(exercise: gluteBridge, value: 12, restSec: 20),
            Block(exercise: plank, value: 20, restSec: 20),
            Block(exercise: childsPose, value: 30, restSec: 0),
          ],
        ),
        const WorkoutDay(
          id: 'bfb_d2', title: 'Day 2 · Core & Cardio', level: Level.beginner, bodyFocus: 'Core & cardio',
          blocks: [
            Block(exercise: marchInPlace, value: 30, restSec: 10),
            Block(exercise: highKnees, value: 30, restSec: 15),
            Block(exercise: crunches, value: 15, restSec: 20),
            Block(exercise: mountainClimbers, value: 25, restSec: 20),
            Block(exercise: sidePlankL, value: 20, restSec: 10),
            Block(exercise: sidePlankR, value: 20, restSec: 15),
            Block(exercise: hamstringStretch, value: 30, restSec: 0),
          ],
        ),
        const WorkoutDay(
          id: 'bfb_d3', title: 'Day 3 · Lower Body', level: Level.beginner, bodyFocus: 'Legs & glutes',
          blocks: [
            Block(exercise: marchInPlace, value: 30, restSec: 10),
            Block(exercise: squats, value: 15, restSec: 20),
            Block(exercise: lunges, value: 12, restSec: 20),
            Block(exercise: gluteBridge, value: 15, restSec: 20),
            Block(exercise: jumpingJacks, value: 30, restSec: 15),
            Block(exercise: plank, value: 25, restSec: 20),
            Block(exercise: childsPose, value: 30, restSec: 0),
          ],
        ),
      ],
    ),
    Plan(
      id: 'quick7',
      title: 'Quick 7-Minute',
      subtitle: '1 day · fast burn',
      days: [
        const WorkoutDay(
          id: 'q7_d1', title: '7-Minute Express', level: Level.intermediate, bodyFocus: 'Full body',
          blocks: [
            Block(exercise: jumpingJacks, value: 40, restSec: 10),
            Block(exercise: squats, value: 15, restSec: 10),
            Block(exercise: pushUps, value: 10, restSec: 10),
            Block(exercise: crunches, value: 15, restSec: 10),
            Block(exercise: mountainClimbers, value: 30, restSec: 10),
            Block(exercise: lunges, value: 12, restSec: 10),
            Block(exercise: plank, value: 30, restSec: 0),
          ],
        ),
      ],
    ),
  ];
}
