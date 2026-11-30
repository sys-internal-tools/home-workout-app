import 'workout_day.dart';

/// A multi-day program.
class Plan {
  final String id;
  final String title;
  final String subtitle;
  final List<WorkoutDay> days;

  const Plan({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.days,
  });
}
