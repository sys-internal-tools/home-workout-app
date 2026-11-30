/// A completed-workout record, persisted locally.
class ProgressEntry {
  final String dateIso;
  final String planId;
  final String dayId;
  final String dayTitle;
  final int durationSec;
  final int exercisesCompleted;

  const ProgressEntry({
    required this.dateIso,
    required this.planId,
    required this.dayId,
    required this.dayTitle,
    required this.durationSec,
    required this.exercisesCompleted,
  });

  Map<String, dynamic> toMap() => {
        'dateIso': dateIso,
        'planId': planId,
        'dayId': dayId,
        'dayTitle': dayTitle,
        'durationSec': durationSec,
        'exercisesCompleted': exercisesCompleted,
      };

  factory ProgressEntry.fromMap(Map<String, dynamic> m) => ProgressEntry(
        dateIso: m['dateIso'] as String,
        planId: m['planId'] as String,
        dayId: m['dayId'] as String,
        dayTitle: m['dayTitle'] as String,
        durationSec: m['durationSec'] as int,
        exercisesCompleted: m['exercisesCompleted'] as int,
      );
}
