import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fitness_profile.dart';
import '../state/app_state.dart';

const List<Color> kAvatarColors = [
  Color(0xFF4F46E5),
  Color(0xFF0EA5E9),
  Color(0xFF059669),
  Color(0xFFF59E0B),
  Color(0xFFEF4444),
  Color(0xFFEC4899),
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.user;
    if (user == null) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 12),
        Center(
          child: GestureDetector(
            onTap: () => _pickAvatar(context, state),
            child: CircleAvatar(
              radius: 48,
              backgroundColor: kAvatarColors[user.avatarIndex % kAvatarColors.length],
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            onPressed: () => _editName(context, state),
            icon: Text(user.name, style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            label: const Icon(Icons.edit, size: 18),
          ),
        ),
        Center(child: Text(user.email, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant))),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat(context, '${state.totalWorkouts}', 'Workouts'),
                _stat(context, '${state.totalMinutes}', 'Minutes'),
              ],
            ),
          ),
        ),
        if (state.profile?.completed ?? false) ...[
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
            child: Text('Your plan', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          _PlanSummary(profile: state.profile!),
        ],
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        SwitchListTile(
          title: const Text('Sound cues'),
          value: state.soundOn,
          onChanged: state.setSound,
        ),
        SwitchListTile(
          title: const Text('Vibration'),
          value: state.vibrateOn,
          onChanged: state.setVibrate,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context, state),
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }

  Widget _stat(BuildContext c, String value, String label) => Column(
        children: [
          Text(value, style: Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          Text(label),
        ],
      );

  Future<void> _editName(BuildContext context, AppState state) async {
    final controller = TextEditingController(text: state.user?.name ?? '');
    final name = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) state.updateProfile(name: name);
  }

  Future<void> _pickAvatar(BuildContext context, AppState state) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: List.generate(kAvatarColors.length, (i) {
            return GestureDetector(
              onTap: () {
                state.updateProfile(avatarIndex: i);
                Navigator.pop(context);
              },
              child: CircleAvatar(radius: 28, backgroundColor: kAvatarColors[i]),
            );
          }),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Your workout history stays on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (ok == true) state.logout();
  }
}

class _PlanSummary extends StatelessWidget {
  const _PlanSummary({required this.profile});
  final FitnessProfile profile;

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[
      if (profile.goal.isNotEmpty) (Icons.flag_outlined, 'Goal', profile.goal),
      (Icons.event_available_outlined, 'Workout days', '${profile.workoutDays.length} / week'),
      (Icons.monitor_weight_outlined, 'Weight',
          '${profile.weightKg.round()} → ${profile.targetWeightKg.round()} kg'),
      (Icons.straighten, 'Height', '${profile.heightCm} cm'),
      (Icons.bolt_outlined, 'Level', profile.experience),
      if (profile.focusAreas.isNotEmpty)
        (Icons.center_focus_strong_outlined, 'Focus', profile.focusAreas.join(', ')),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            for (final r in rows)
              ListTile(
                dense: true,
                leading: Icon(r.$1),
                title: Text(r.$2),
                trailing: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 170),
                  child: Text(r.$3, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
