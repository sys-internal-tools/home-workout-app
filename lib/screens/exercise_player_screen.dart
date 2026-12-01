import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../models/progress_entry.dart';
import '../models/workout_day.dart';
import '../services/tts_service.dart';
import '../state/app_state.dart';
import '../widgets/circular_countdown.dart';
import '../widgets/exercise_image.dart';
import 'summary_screen.dart';

enum _Kind { getReady, work, rest }

/// A playable segment: a get-ready prep, an exercise, or a rest.
/// For [rest] and [getReady], [block] is the exercise being prepared for.
class _Seg {
  _Seg(this.kind, this.block, this.exIndex, this.seconds);
  final _Kind kind;
  final Block block;
  final int exIndex; // 0-based index of the exercise in the day
  final int seconds; // countdown length; 0 => rep-based work (manual Done)
}

class ExercisePlayerScreen extends StatefulWidget {
  const ExercisePlayerScreen({super.key, required this.workout});

  final WorkoutDay workout;

  @override
  State<ExercisePlayerScreen> createState() => _ExercisePlayerScreenState();
}

class _ExercisePlayerScreenState extends State<ExercisePlayerScreen> {
  static const int _getReadySecs = 5;

  late final List<_Seg> _segs;
  int _i = 0;
  Timer? _timer;
  int _remaining = 0;
  int _total = 1;
  bool _paused = false;
  int _completed = 0;
  late final DateTime _start;
  final TtsService _tts = TtsService();

  int get _exerciseCount => widget.workout.blocks.length;

  @override
  void initState() {
    super.initState();
    _start = DateTime.now();
    _segs = _buildSegments();
    WakelockPlus.enable();
    _tts.init();
    _startSeg();
  }

  void _say(String text) {
    if (!mounted) return;
    if (context.read<AppState>().soundOn) _tts.say(text);
  }

  void _announce(_Seg s) {
    switch (s.kind) {
      case _Kind.getReady:
        _say('Get ready. ${s.block.exercise.name}');
      case _Kind.work:
        _say(s.block.isTimed
            ? '${s.block.exercise.name}. ${s.block.value} seconds'
            : '${s.block.exercise.name}. ${s.block.value} reps');
      case _Kind.rest:
        _say('Rest. Next up, ${s.block.exercise.name}');
    }
  }

  List<_Seg> _buildSegments() {
    final blocks = widget.workout.blocks;
    final segs = <_Seg>[
      _Seg(_Kind.getReady, blocks.first, 0, _getReadySecs),
    ];
    for (var i = 0; i < blocks.length; i++) {
      final b = blocks[i];
      segs.add(_Seg(_Kind.work, b, i, b.isTimed ? b.value : 0));
      if (i < blocks.length - 1 && b.restSec > 0) {
        segs.add(_Seg(_Kind.rest, blocks[i + 1], i + 1, b.restSec));
      }
    }
    return segs;
  }

  void _startSeg() {
    _timer?.cancel();
    final s = _segs[_i];
    _total = s.seconds > 0 ? s.seconds : 1;
    _remaining = s.seconds;
    setState(() {});
    _announce(s);
    final isManualReps = s.kind == _Kind.work && !s.block.isTimed;
    if (s.seconds > 0 && !isManualReps) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_paused) return;
        if (_remaining >= 1 && _remaining <= 3) _say('$_remaining');
        if (_remaining <= 1) {
          t.cancel();
          _onSegDone();
        } else {
          setState(() => _remaining--);
        }
      });
    }
  }

  void _onSegDone() {
    if (_segs[_i].kind == _Kind.work) _completed++;
    _buzz();
    if (_i >= _segs.length - 1) {
      _finish();
    } else {
      setState(() => _i++);
      _startSeg();
    }
  }

  void _skip() {
    _timer?.cancel();
    _onSegDone();
  }

  void _addRest() {
    setState(() {
      _remaining += 20;
      _total += 20;
    });
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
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
      planId: widget.workout.bodyPart,
      dayId: widget.workout.id,
      dayTitle: widget.workout.title,
      durationSec: duration,
      exercisesCompleted: _completed,
    );
    await context.read<AppState>().recordCompletion(entry);
    if (!mounted) return;
    _say('Workout complete. Great job!');
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SummaryScreen(entry: entry)),
    );
  }

  Future<void> _confirmQuit() async {
    final wasPaused = _paused;
    setState(() => _paused = true);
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
    if (quit == true && mounted) {
      Navigator.pop(context);
    } else if (mounted) {
      setState(() => _paused = wasPaused);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tts.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seg = _segs[_i];
    final isRest = seg.kind == _Kind.rest;
    final cs = Theme.of(context).colorScheme;
    final panelColor = isRest ? cs.primary : cs.surfaceContainerHighest;
    final onPanel = isRest ? cs.onPrimary : cs.onSurface;

    return Scaffold(
      backgroundColor: panelColor,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(
              progress: (_i + 1) / _segs.length,
              onClose: _confirmQuit,
            ),
            // Animation stage (clean light background)
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.all(20),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: ExerciseImage(
                    key: ValueKey('img_${seg.block.exercise.id}_$_i'),
                    asset: seg.block.exercise.assetPath,
                  ),
                ),
              ),
            ),
            // Control panel
            Expanded(
              flex: 4,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.06),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey('panel_$_i'),
                  child: _buildPanel(seg, onPanel, cs),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel(_Seg seg, Color onPanel, ColorScheme cs) {
    switch (seg.kind) {
      case _Kind.getReady:
        return _GetReadyPanel(
          name: seg.block.exercise.name,
          remaining: _remaining,
          total: _total,
          onPanel: onPanel,
          accent: cs.primary,
          paused: _paused,
          onSkip: _skip,
          onPauseToggle: _togglePause,
        );
      case _Kind.rest:
        return _RestPanel(
          nextName: seg.block.exercise.name,
          nextTarget: seg.block.isTimed ? '${seg.block.value}s' : '× ${seg.block.value}',
          nextIndex: seg.exIndex + 1,
          count: _exerciseCount,
          remaining: _remaining,
          total: _total,
          onPanel: onPanel,
          onAdd20: _addRest,
          onSkip: _skip,
        );
      case _Kind.work:
        return _WorkPanel(
          name: seg.block.exercise.name,
          index: seg.exIndex + 1,
          count: _exerciseCount,
          isTimed: seg.block.isTimed,
          remaining: _remaining,
          total: _total,
          reps: seg.block.value,
          paused: _paused,
          onPanel: onPanel,
          accent: cs.primary,
          onDoneOrSkip: _skip,
          onPauseToggle: _togglePause,
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.progress, required this.onClose});
  final double progress;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress, minHeight: 6),
            ),
          ),
        ],
      ),
    );
  }
}

class _GetReadyPanel extends StatelessWidget {
  const _GetReadyPanel({
    required this.name,
    required this.remaining,
    required this.total,
    required this.onPanel,
    required this.accent,
    required this.paused,
    required this.onSkip,
    required this.onPauseToggle,
  });
  final String name;
  final int remaining;
  final int total;
  final Color onPanel;
  final Color accent;
  final bool paused;
  final VoidCallback onSkip;
  final VoidCallback onPauseToggle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Ready to go!',
              style: text.headlineMedium?.copyWith(color: accent, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(name, style: text.titleLarge?.copyWith(color: onPanel)),
          const SizedBox(height: 20),
          CircularCountdown(
            progress: total == 0 ? 0 : remaining / total,
            label: '$remaining',
            color: accent,
            trackColor: onPanel.withValues(alpha: 0.15),
            textColor: onPanel,
            size: 150,
          ),
          const SizedBox(height: 20),
          TextButton(onPressed: onSkip, child: const Text('Skip')),
        ],
      ),
    );
  }
}

class _WorkPanel extends StatelessWidget {
  const _WorkPanel({
    required this.name,
    required this.index,
    required this.count,
    required this.isTimed,
    required this.remaining,
    required this.total,
    required this.reps,
    required this.paused,
    required this.onPanel,
    required this.accent,
    required this.onDoneOrSkip,
    required this.onPauseToggle,
  });
  final String name;
  final int index;
  final int count;
  final bool isTimed;
  final int remaining;
  final int total;
  final int reps;
  final bool paused;
  final Color onPanel;
  final Color accent;
  final VoidCallback onDoneOrSkip;
  final VoidCallback onPauseToggle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        children: [
          Text('$index of $count',
              style: text.titleMedium?.copyWith(color: onPanel.withValues(alpha: 0.7))),
          const SizedBox(height: 4),
          Text(name,
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(color: accent, fontWeight: FontWeight.bold)),
          const Spacer(),
          if (isTimed)
            CircularCountdown(
              progress: total == 0 ? 0 : remaining / total,
              label: paused ? '⏸' : '$remaining',
              color: accent,
              trackColor: onPanel.withValues(alpha: 0.15),
              textColor: onPanel,
              size: 150,
            )
          else
            Text('× $reps',
                style: text.displayMedium?.copyWith(color: onPanel, fontWeight: FontWeight.bold)),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onDoneOrSkip,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(isTimed ? 'Skip' : 'Done'),
              ),
            ),
          ),
          if (isTimed)
            TextButton.icon(
              onPressed: onPauseToggle,
              icon: Icon(paused ? Icons.play_arrow : Icons.pause),
              label: Text(paused ? 'Resume' : 'Pause'),
            ),
        ],
      ),
    );
  }
}

class _RestPanel extends StatelessWidget {
  const _RestPanel({
    required this.nextName,
    required this.nextTarget,
    required this.nextIndex,
    required this.count,
    required this.remaining,
    required this.total,
    required this.onPanel,
    required this.onAdd20,
    required this.onSkip,
  });
  final String nextName;
  final String nextTarget;
  final int nextIndex;
  final int count;
  final int remaining;
  final int total;
  final Color onPanel;
  final VoidCallback onAdd20;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next $nextIndex / $count',
                        style: text.titleSmall?.copyWith(color: onPanel.withValues(alpha: 0.8))),
                    Text(nextName,
                        style: text.titleLarge?.copyWith(color: onPanel, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Text(nextTarget, style: text.titleLarge?.copyWith(color: onPanel)),
            ],
          ),
          const Spacer(),
          Text('Rest', style: text.headlineMedium?.copyWith(color: onPanel, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          CircularCountdown(
            progress: total == 0 ? 0 : remaining / total,
            label: '$remaining',
            color: onPanel,
            trackColor: onPanel.withValues(alpha: 0.25),
            textColor: onPanel,
            size: 130,
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onAdd20,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: onPanel,
                    side: BorderSide(color: onPanel.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Text('+20 sec'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: onSkip,
                  style: FilledButton.styleFrom(
                    backgroundColor: onPanel,
                    foregroundColor: Theme.of(context).colorScheme.primary,
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Text('Skip'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
