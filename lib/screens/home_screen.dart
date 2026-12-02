import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout_day.dart';
import '../state/app_state.dart';
import 'day_detail_screen.dart';

/// Home tab: greeting, weekly goal, and workouts grouped by body part.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final name = state.user?.name ?? '';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10, left: 4),
            child: Text('Hi, $name 👋',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          ),
        const _WeekGoalCard(),
        const SizedBox(height: 8),
        for (final part in state.bodyParts) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 22,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                Text(part,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          for (final w in state.catalog.where((w) => w.bodyPart == part)) _WorkoutCard(workout: w),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

class _WeekGoalCard extends StatelessWidget {
  const _WeekGoalCard();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final cs = Theme.of(context).colorScheme;
    final week = state.currentWeek;
    final done = state.completedDatesThisWeek;
    final now = DateTime.now();
    final todayYmd =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Card(
      color: cs.primary,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Week Goal',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: cs.onPrimary, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${state.completedThisWeek}/${state.weeklyTarget}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: cs.onPrimary)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final day = week[i];
                final ymd =
                    '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
                final isDone = done.contains(ymd);
                final isToday = ymd == todayYmd;
                return Column(
                  children: [
                    Text(labels[i], style: TextStyle(color: cs.onPrimary)),
                    const SizedBox(height: 8),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? cs.onPrimary : cs.onPrimary.withValues(alpha: 0.18),
                        border: isToday ? Border.all(color: cs.onPrimary, width: 2) : null,
                      ),
                      child: isDone
                          ? Icon(Icons.check, size: 20, color: cs.primary)
                          : Center(
                              child: Text('${day.day}',
                                  style: TextStyle(color: cs.onPrimary, fontSize: 12))),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({required this.workout});
  final WorkoutDay workout;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: _Bolts(level: workout.level),
        title: Text(workout.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${workout.estimatedMinutes} min · ${workout.blocks.length} exercises'),
        trailing: const Icon(Icons.play_circle_outline),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DayDetailScreen(workout: workout)),
        ),
      ),
    );
  }
}

class _Bolts extends StatelessWidget {
  const _Bolts({required this.level});
  final Level level;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 48,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          3,
          (i) => Icon(
            Icons.bolt,
            size: 16,
            color: i < level.intensity ? cs.primary : cs.onSurface.withValues(alpha: 0.2),
          ),
        ),
      ),
    );
  }
}
