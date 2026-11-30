import 'package:flutter_test/flutter_test.dart';
import 'package:home_workout_app/data/seed_data.dart';
import 'package:home_workout_app/models/exercise.dart';

void main() {
  test('seed data is well-formed', () {
    expect(SeedData.plans, isNotEmpty);
    for (final plan in SeedData.plans) {
      expect(plan.days, isNotEmpty, reason: 'plan ${plan.id} has no days');
      for (final day in plan.days) {
        expect(day.blocks, isNotEmpty, reason: 'day ${day.id} has no blocks');
        expect(day.estimatedMinutes, greaterThan(0));
        for (final b in day.blocks) {
          expect(b.value, greaterThan(0));
          expect(b.restSec, greaterThanOrEqualTo(0));
        }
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
