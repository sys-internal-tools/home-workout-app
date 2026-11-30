import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Sound cues'),
            subtitle: const Text('Countdown & completion sounds (add audio assets to enable)'),
            value: state.soundOn,
            onChanged: state.setSound,
          ),
          SwitchListTile(
            title: const Text('Vibration'),
            subtitle: const Text('Haptic feedback on transitions'),
            value: state.vibrateOn,
            onChanged: state.setVibrate,
          ),
          const Divider(),
          const AboutListTile(
            applicationName: 'Home Workout',
            applicationVersion: '0.1.0',
            icon: Icon(Icons.info_outline),
            aboutBoxChildren: [
              Text('A clean-room, no-equipment home workout app built with Flutter.'),
            ],
            child: Text('About'),
          ),
        ],
      ),
    );
  }
}
