import '../models/exercise.dart';
import '../models/workout_day.dart';

/// Original seed content. Exercise names are generic; plan compositions are ours.
class SeedData {
  // ---- Exercise library ----
  static const marchInPlace = Exercise(
    id: 'march', name: 'March in Place', measure: MeasureType.time, muscleGroup: 'Warm-up',
    instructions: ['Lift your knees to hip height, one at a time.', 'Swing the opposite arm naturally.'],
  );
  static const jumpingJacks = Exercise(
    id: 'jumping_jacks', name: 'Jumping Jacks', measure: MeasureType.time, muscleGroup: 'Cardio',
    instructions: ['Feet together, arms at your sides.', 'Jump feet wide while raising arms overhead.', 'Jump back to start.'],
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

  // ---- Catalog: body parts, each with Beginner/Intermediate/Advance ----
  static const bodyParts = ['Full Body', 'Core & Abs', 'Legs & Glutes', 'Chest & Arms', 'Cardio'];

  static final List<WorkoutDay> catalog = [
    ..._tiers('Full Body', marchInPlace, [jumpingJacks, squats, pushUps, gluteBridge, plank, mountainClimbers], childsPose),
    ..._tiers('Core & Abs', highKnees, [crunches, plank, mountainClimbers, sidePlankL, sidePlankR], hamstringStretch),
    ..._tiers('Legs & Glutes', marchInPlace, [squats, lunges, gluteBridge, jumpingJacks], childsPose),
    ..._tiers('Chest & Arms', jumpingJacks, [kneePushUps, pushUps, plank, mountainClimbers], childsPose),
    ..._tiers('Cardio', marchInPlace, [jumpingJacks, highKnees, mountainClimbers, squats], hamstringStretch),
  ];

  static List<WorkoutDay> workoutsFor(String bodyPart) =>
      catalog.where((w) => w.bodyPart == bodyPart).toList();

  // Build the three difficulty tiers for a body part from a shared move set.
  static List<WorkoutDay> _tiers(String part, Exercise warmup, List<Exercise> moves, Exercise cooldown) =>
      [Level.beginner, Level.intermediate, Level.advanced]
          .map((lvl) => _build(part, lvl, warmup, moves, cooldown))
          .toList();

  static WorkoutDay _build(String part, Level lvl, Exercise warmup, List<Exercise> moves, Exercise cooldown) {
    final reps = switch (lvl) { Level.beginner => 10, Level.intermediate => 14, Level.advanced => 18 };
    final time = switch (lvl) { Level.beginner => 20, Level.intermediate => 30, Level.advanced => 40 };
    final rest = switch (lvl) { Level.beginner => 20, Level.intermediate => 15, Level.advanced => 10 };
    final blocks = <Block>[
      Block(exercise: warmup, value: 30, restSec: rest),
      for (final e in moves)
        Block(exercise: e, value: e.measure == MeasureType.time ? time : reps, restSec: rest),
      Block(exercise: cooldown, value: 30, restSec: 0),
    ];
    final slug = part.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '_');
    return WorkoutDay(
      id: '${slug}_${lvl.name}',
      title: '$part ${lvl.label}',
      level: lvl,
      bodyPart: part,
      blocks: blocks,
    );
  }
}
