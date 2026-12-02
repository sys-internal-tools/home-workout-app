import 'package:flutter_test/flutter_test.dart';
import 'package:home_workout_app/data/seed_data.dart';
import 'package:home_workout_app/models/exercise.dart';

void main() {
  test('catalog is well-formed', () {
    expect(SeedData.catalog, isNotEmpty);
    expect(SeedData.bodyParts, isNotEmpty);
    for (final part in SeedData.bodyParts) {
      expect(SeedData.workoutsFor(part), isNotEmpty, reason: 'no workouts for $part');
    }
    for (final w in SeedData.catalog) {
      expect(w.blocks, isNotEmpty, reason: '${w.id} has no blocks');
      expect(w.estimatedMinutes, greaterThan(0));
      for (final b in w.blocks) {
        expect(b.value, greaterThan(0));
        expect(b.restSec, greaterThanOrEqualTo(0));
      }
    }
  });

  test('timed vs rep exercises are distinguished', () {
    const timed = Exercise(
      id: 't', name: 'Plank', measure: MeasureType.time, muscleGroup: 'Core');
    const reps = Exercise(
      id: 'r', name: 'Squat', measure: MeasureType.reps, muscleGroup: 'Legs');
    expect(timed.measure, MeasureType.time);
    expect(reps.measure, MeasureType.reps);
  });
}
