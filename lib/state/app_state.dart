import 'package:flutter/foundation.dart';
import '../models/plan.dart';
import '../models/progress_entry.dart';
import '../data/seed_data.dart';
import '../services/progress_repository.dart';

/// App-wide state: available plans, workout history, and settings.
class AppState extends ChangeNotifier {
  AppState(this._repo);

  final ProgressRepository _repo;

  final List<Plan> plans = SeedData.plans;
  List<ProgressEntry> history = [];
  bool onboarded = false;
  bool soundOn = true;
  bool vibrateOn = true;

  Future<void> init() async {
    onboarded = await _repo.getOnboarded();
    soundOn = await _repo.getBool('soundOn', true);
    vibrateOn = await _repo.getBool('vibrateOn', true);
    history = await _repo.loadHistory();
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboarded = true;
    await _repo.setOnboarded(true);
    notifyListeners();
  }

  Future<void> setSound(bool v) async {
    soundOn = v;
    await _repo.setBool('soundOn', v);
    notifyListeners();
  }

  Future<void> setVibrate(bool v) async {
    vibrateOn = v;
    await _repo.setBool('vibrateOn', v);
    notifyListeners();
  }

  Future<void> recordCompletion(ProgressEntry entry) async {
    history = [entry, ...history];
    await _repo.saveHistory(history);
    notifyListeners();
  }

  int get totalWorkouts => history.length;
  int get totalMinutes =>
      (history.fold<int>(0, (sum, e) => sum + e.durationSec) / 60).round();
}
