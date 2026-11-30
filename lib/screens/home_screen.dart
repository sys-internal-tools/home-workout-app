import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/plan.dart';
import '../state/app_state.dart';
import 'day_detail_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Workout'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'History',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatsCard(workouts: state.totalWorkouts, minutes: state.totalMinutes),
          const SizedBox(height: 8),
          for (final plan in state.plans) _PlanCard(plan: plan),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.workouts, required this.minutes});

  final int workouts;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _stat(context, '$workouts', 'Workouts'),
            _stat(context, '$minutes', 'Minutes'),
          ],
        ),
      ),
    );
  }

  Widget _stat(BuildContext c, String value, String label) => Column(
        children: [
          Text(
            value,
            style: Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(label, style: Theme.of(c).textTheme.bodySmall),
        ],
      );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ExpansionTile(
        title: Text(plan.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(plan.subtitle),
        childrenPadding: const EdgeInsets.only(bottom: 8),
        children: [
          for (final day in plan.days)
            ListTile(
              leading: const Icon(Icons.play_circle_outline),
              title: Text(day.title),
              subtitle: Text('${day.blocks.length} exercises · ~${day.estimatedMinutes} min'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DayDetailScreen(plan: plan, day: day),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
