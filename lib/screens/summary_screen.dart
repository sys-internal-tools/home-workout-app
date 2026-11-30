import 'package:flutter/material.dart';

import '../models/progress_entry.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.entry});

  final ProgressEntry entry;

  @override
  Widget build(BuildContext context) {
    final minutes = (entry.durationSec / 60).toStringAsFixed(1);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(Icons.emoji_events, size: 96, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                'Workout Complete!',
                style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              Text(entry.dayTitle, style: text.titleMedium),
              const SizedBox(height: 8),
              Text('$minutes min · ${entry.exercisesCompleted} exercises'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Done'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
