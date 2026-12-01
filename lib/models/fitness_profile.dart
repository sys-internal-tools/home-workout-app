/// Answers collected by the post-sign-in personalization wizard.
class FitnessProfile {
  final String gender; // 'Man' | 'Woman' | ''
  final List<String> focusAreas;
  final String goal;
  final int currentShape; // 0 Muscular .. 4 Obese
  final int desiredShape;
  final String experience; // Beginner | Intermediate | Expert
  final bool sedentary;
  final int plankHold; // 0 <20s, 1 20-60s, 2 >60s
  final int legRaises; // 0 <20, 1 20-60, 2 >60
  final String name;
  final String dobIso; // yyyy-mm-dd or ''
  final int heightCm;
  final double weightKg;
  final double targetWeightKg;
  final List<int> workoutDays; // 0=Sun .. 6=Sat
  final bool completed;

  const FitnessProfile({
    this.gender = '',
    this.focusAreas = const [],
    this.goal = '',
    this.currentShape = 2,
    this.desiredShape = 1,
    this.experience = 'Beginner',
    this.sedentary = false,
    this.plankHold = 0,
    this.legRaises = 0,
    this.name = '',
    this.dobIso = '',
    this.heightCm = 170,
    this.weightKg = 70,
    this.targetWeightKg = 65,
    this.workoutDays = const [1, 3, 5],
    this.completed = false,
  });

  FitnessProfile copyWith({
    String? gender,
    List<String>? focusAreas,
    String? goal,
    int? currentShape,
    int? desiredShape,
    String? experience,
    bool? sedentary,
    int? plankHold,
    int? legRaises,
    String? name,
    String? dobIso,
    int? heightCm,
    double? weightKg,
    double? targetWeightKg,
    List<int>? workoutDays,
    bool? completed,
  }) =>
      FitnessProfile(
        gender: gender ?? this.gender,
        focusAreas: focusAreas ?? this.focusAreas,
        goal: goal ?? this.goal,
        currentShape: currentShape ?? this.currentShape,
        desiredShape: desiredShape ?? this.desiredShape,
        experience: experience ?? this.experience,
        sedentary: sedentary ?? this.sedentary,
        plankHold: plankHold ?? this.plankHold,
        legRaises: legRaises ?? this.legRaises,
        name: name ?? this.name,
        dobIso: dobIso ?? this.dobIso,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
        targetWeightKg: targetWeightKg ?? this.targetWeightKg,
        workoutDays: workoutDays ?? this.workoutDays,
        completed: completed ?? this.completed,
      );

  Map<String, dynamic> toMap() => {
        'gender': gender,
        'focusAreas': focusAreas,
        'goal': goal,
        'currentShape': currentShape,
        'desiredShape': desiredShape,
        'experience': experience,
        'sedentary': sedentary,
        'plankHold': plankHold,
        'legRaises': legRaises,
        'name': name,
        'dobIso': dobIso,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'targetWeightKg': targetWeightKg,
        'workoutDays': workoutDays,
        'completed': completed,
      };

  factory FitnessProfile.fromMap(Map<String, dynamic> m) => FitnessProfile(
        gender: m['gender'] as String? ?? '',
        focusAreas: (m['focusAreas'] as List?)?.cast<String>() ?? const [],
        goal: m['goal'] as String? ?? '',
        currentShape: (m['currentShape'] as num?)?.toInt() ?? 2,
        desiredShape: (m['desiredShape'] as num?)?.toInt() ?? 1,
        experience: m['experience'] as String? ?? 'Beginner',
        sedentary: m['sedentary'] as bool? ?? false,
        plankHold: (m['plankHold'] as num?)?.toInt() ?? 0,
        legRaises: (m['legRaises'] as num?)?.toInt() ?? 0,
        name: m['name'] as String? ?? '',
        dobIso: m['dobIso'] as String? ?? '',
        heightCm: (m['heightCm'] as num?)?.toInt() ?? 170,
        weightKg: (m['weightKg'] as num?)?.toDouble() ?? 70,
        targetWeightKg: (m['targetWeightKg'] as num?)?.toDouble() ?? 65,
        workoutDays: (m['workoutDays'] as List?)?.cast<num>().map((e) => e.toInt()).toList() ??
            const [1, 3, 5],
        completed: m['completed'] as bool? ?? false,
      );
}
