import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/personalization_screen.dart';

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
        builder: (_, state, __) {
          final Widget screen;
          if (!state.onboarded) {
            screen = const OnboardingScreen();
          } else if (!state.isLoggedIn) {
            screen = const AuthScreen();
          } else if (state.needsPersonalization) {
            screen = const PersonalizationScreen();
          } else {
            screen = const MainShell();
          }
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: KeyedSubtree(
              key: ValueKey(screen.runtimeType),
              child: screen,
            ),
          );
        },
      ),
    );
  }
}
