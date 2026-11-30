import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final history = state.history;
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.isEmpty
          ? const Center(child: Text('No workouts yet. Get moving!'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _stat(context, '${state.totalWorkouts}', 'Total'),
                        _stat(context, '${state.totalMinutes}', 'Minutes'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final e in history)
                  ListTile(
                    leading: const Icon(Icons.check_circle, color: Colors.green),
                    title: Text(e.dayTitle),
                    subtitle: Text(e.dateIso.split('T').first),
                    trailing: Text('${(e.durationSec / 60).toStringAsFixed(0)}m'),
                  ),
              ],
            ),
    );
  }

  Widget _stat(BuildContext c, String value, String label) => Column(
        children: [
          Text(
            value,
            style: Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(label),
        ],
      );
}
