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

/// A single day's workout: an ordered list of blocks.
class WorkoutDay {
  final String id;
  final String title;
  final Level level;
  final String bodyFocus;
  final List<Block> blocks;

  const WorkoutDay({
    required this.id,
    required this.title,
    required this.level,
    required this.bodyFocus,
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
