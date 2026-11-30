/// How an exercise is measured: hold/run for a number of seconds, or do a
/// number of repetitions.
enum MeasureType { reps, time }

/// A single exercise definition. [animationAsset] is intentionally nullable:
/// supply your own gif/png under assets/exercises/ and wire it up here.
class Exercise {
  final String id;
  final String name;
  final MeasureType measure;
  final String muscleGroup;
  final List<String> instructions;
  final String? animationAsset;

  const Exercise({
    required this.id,
    required this.name,
    required this.measure,
    required this.muscleGroup,
    this.instructions = const [],
    this.animationAsset,
  });

  /// Resolved media path. By convention each exercise's media lives at
  /// `assets/exercises/<id>.png`; set [animationAsset] to override. You can
  /// replace the file with a real image or an animated GIF keeping the same
  /// name — Flutter detects the format from the bytes, so a GIF will animate.
  String get assetPath => animationAsset ?? 'assets/exercises/$id.png';
}
