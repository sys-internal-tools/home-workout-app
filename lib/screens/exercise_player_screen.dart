import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/plan.dart';
import '../models/progress_entry.dart';
import '../models/workout_day.dart';
import '../state/app_state.dart';
import 'summary_screen.dart';

class ExercisePlayerScreen extends StatefulWidget {
  const ExercisePlayerScreen({super.key, required this.plan, required this.day});

  final Plan plan;
  final WorkoutDay day;

  @override
  State<ExercisePlayerScreen> createState() => _ExercisePlayerScreenState();
}

class _ExercisePlayerScreenState extends State<ExercisePlayerScreen> {
  late final List<_Step> _steps;
  int _index = 0;
  Timer? _timer;
  int _remaining = 0;
  int _completed = 0;
  late final DateTime _start;

  @override
  void initState() {
    super.initState();
    _start = DateTime.now();
    _steps = _buildSteps(widget.day);
    WakelockPlus.enable();
    _startStep();
  }

  List<_Step> _buildSteps(WorkoutDay day) {
    final steps = <_Step>[];
    for (var i = 0; i < day.blocks.length; i++) {
      final b = day.blocks[i];
      steps.add(_Step.exercise(b));
      if (b.restSec > 0 && i < day.blocks.length - 1) {
        steps.add(_Step.rest(b.restSec, day.blocks[i + 1].exercise.name));
      }
    }
    return steps;
  }

  void _startStep() {
    _timer?.cancel();
    final step = _steps[_index];
    if (step.isRest) {
      _remaining = step.seconds;
      _startCountdown();
    } else if (step.block!.isTimed) {
      _remaining = step.block!.value;
      _startCountdown();
    } else {
      // Rep-based: wait for the user to tap Done.
      _remaining = 0;
      setState(() {});
    }
  }

  void _startCountdown() {
    setState(() {});
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        _onStepFinished();
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _onStepFinished() {
    if (!_steps[_index].isRest) _completed++;
    _buzz();
    _advance();
  }

  void _advance() {
    if (_index >= _steps.length - 1) {
      _finish();
      return;
    }
    setState(() => _index++);
    _startStep();
  }

  /// Skip (timed) or complete (reps) the current step.
  void _skip() {
    _timer?.cancel();
    _onStepFinished();
  }

  void _buzz() {
    if (!mounted) return;
    if (context.read<AppState>().vibrateOn) HapticFeedback.mediumImpact();
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final duration = DateTime.now().difference(_start).inSeconds;
    final entry = ProgressEntry(
      dateIso: DateTime.now().toIso8601String(),
      planId: widget.plan.id,
      dayId: widget.day.id,
      dayTitle: widget.day.title,
      durationSec: duration,
      exercisesCompleted: _completed,
    );
    await context.read<AppState>().recordCompletion(entry);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SummaryScreen(entry: entry)),
    );
  }

  Future<void> _confirmQuit() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Quit workout?'),
        content: const Text("This session won't be saved."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Quit'),
          ),
        ],
      ),
    );
    if (quit == true && mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_index];
    final progress = (_index + 1) / _steps.length;
    return Scaffold(
      appBar: AppBar(
        title: Text('${_index + 1} / ${_steps.length}'),
        actions: [
          IconButton(onPressed: _confirmQuit, icon: const Icon(Icons.close)),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: progress),
        ),
      ),
      body: step.isRest ? _buildRest(step) : _buildExercise(step),
    );
  }

  Widget _buildExercise(_Step step) {
    final b = step.block!;
    final ex = b.exercise;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Expanded(child: Center(child: _AnimationBox(asset: ex.assetPath))),
          Text(
            ex.name,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          Text(ex.muscleGroup, style: text.bodySmall),
          const SizedBox(height: 16),
          Text(
            b.isTimed ? '$_remaining' : 'x${b.value}',
            style: text.displayMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (ex.instructions.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final s in ex.instructions) Text('•  $s')],
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _skip,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(b.isTimed ? 'Skip' : 'Done'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRest(_Step step) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Rest', style: text.headlineMedium),
          const SizedBox(height: 8),
          Text(
            '$_remaining',
            style: text.displayLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Next: ${step.nextName}', style: text.bodyLarge),
          const SizedBox(height: 24),
          OutlinedButton(onPressed: _skip, child: const Text('Skip rest')),
        ],
      ),
    );
  }
}

/// A playable step: either an exercise block or a rest interval.
class _Step {
  final Block? block;
  final int seconds;
  final String nextName;
  final bool isRest;

  _Step.exercise(this.block)
      : seconds = 0,
        nextName = '',
        isRest = false;

  _Step.rest(this.seconds, this.nextName)
      : block = null,
        isRest = true;
}

/// Renders an exercise's media from assets. A GIF animates automatically.
/// Falls back to a placeholder icon if the asset is missing or fails to decode,
/// so the app still runs before real media is added.
class _AnimationBox extends StatelessWidget {
  const _AnimationBox({required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (context, error, stack) => Center(
          child: Icon(Icons.fitness_center, size: 96, color: cs.onPrimaryContainer),
        ),
      ),
    );
  }
}
