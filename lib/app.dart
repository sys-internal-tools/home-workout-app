import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';

class HomeWorkoutApp extends StatelessWidget {
  const HomeWorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Home Workout',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Consumer<AppState>(
        builder: (_, state, __) =>
            state.onboarded ? const HomeScreen() : const OnboardingScreen(),
      ),
    );
  }
}
