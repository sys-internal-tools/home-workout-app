import 'exercise.dart';

/// One slot in a workout: an exercise plus its target (seconds or reps) and the
/// rest that follows it.
class Block {
  final Exercise exercise;
  final int value; // seconds if the exercise is timed, otherwise rep count
  final int restSec;

  const Block({required this.exercise, required this.value, this.restSec = 15});

  bool get isTimed => exercise.measure == MeasureType.time;
}

enum Level { beginner, intermediate, advanced }

extension LevelInfo on Level {
  String get label => switch (this) {
        Level.beginner => 'Beginner',
        Level.intermediate => 'Intermediate',
        Level.advanced => 'Advance',
      };

  /// 1–3, used for the difficulty "bolts" indicator.
  int get intensity => switch (this) {
        Level.beginner => 1,
        Level.intermediate => 2,
        Level.advanced => 3,
      };
}

/// A single workout session: an ordered list of blocks, tagged with a body part
/// and difficulty so the home screen can group them.
class WorkoutDay {
  final String id;
  final String title;
  final Level level;
  final String bodyPart;
  final List<Block> blocks;

  const WorkoutDay({
    required this.id,
    required this.title,
    required this.level,
    required this.bodyPart,
    required this.blocks,
  });

  /// Rough estimate: timed blocks use their seconds, rep blocks ~3s/rep, plus rest.
  int get estimatedMinutes {
    var seconds = 0;
    for (final b in blocks) {
      seconds += (b.isTimed ? b.value : b.value * 3) + b.restSec;
    }
    return (seconds / 60).ceil();
  }
}
