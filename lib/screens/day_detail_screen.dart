import 'package:flutter/material.dart';

import '../models/workout_day.dart';
import 'exercise_player_screen.dart';

class DayDetailScreen extends StatelessWidget {
  const DayDetailScreen({super.key, required this.workout});

  final WorkoutDay workout;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(workout.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Chip(label: Text(workout.bodyPart)),
              const SizedBox(width: 8),
              Chip(label: Text(workout.level.label)),
            ],
          ),
          const SizedBox(height: 8),
          Text('~${workout.estimatedMinutes} min · ${workout.blocks.length} exercises',
              style: text.titleMedium),
          const Divider(height: 24),
          for (final b in workout.blocks)
            ListTile(
              dense: true,
              leading: CircleAvatar(child: Text(b.exercise.name.substring(0, 1))),
              title: Text(b.exercise.name),
              subtitle: Text(b.exercise.muscleGroup),
              trailing: Text(b.isTimed ? '${b.value}s' : 'x${b.value}'),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Start Workout'),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ExercisePlayerScreen(workout: workout)),
            ),
          ),
        ),
      ),
    );
  }
}
