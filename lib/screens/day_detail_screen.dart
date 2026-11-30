import 'package:flutter/material.dart';

import '../models/plan.dart';
import '../models/workout_day.dart';
import 'exercise_player_screen.dart';

class DayDetailScreen extends StatelessWidget {
  const DayDetailScreen({super.key, required this.plan, required this.day});

  final Plan plan;
  final WorkoutDay day;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(day.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(day.bodyFocus, style: Theme.of(context).textTheme.titleMedium),
          Text('~${day.estimatedMinutes} min · ${day.blocks.length} exercises'),
          const Divider(height: 24),
          for (final b in day.blocks)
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
              MaterialPageRoute(
                builder: (_) => ExercisePlayerScreen(plan: plan, day: day),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
