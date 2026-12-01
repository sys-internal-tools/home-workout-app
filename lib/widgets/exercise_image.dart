import 'package:flutter/material.dart';

/// The exercise demonstration animation on a clean light stage.
/// GIF/animated assets animate automatically; falls back to an icon if missing.
class ExerciseImage extends StatelessWidget {
  const ExerciseImage({super.key, required this.asset});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => Icon(
        Icons.fitness_center,
        size: 96,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.35),
      ),
    );
  }
}
