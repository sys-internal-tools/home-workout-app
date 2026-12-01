import 'package:flutter/foundation.dart';
import '../models/fitness_profile.dart';
import '../models/progress_entry.dart';
import '../models/user_account.dart';
import '../models/workout_day.dart';
import '../data/seed_data.dart';
import '../services/auth_repository.dart';
import '../services/progress_repository.dart';

/// App-wide state: auth, plans, workout history, and settings.
class AppState extends ChangeNotifier {
  AppState(this._repo, this._auth);

  final ProgressRepository _repo;
  final AuthRepository _auth;

  final List<WorkoutDay> catalog = SeedData.catalog;
  final List<String> bodyParts = SeedData.bodyParts;
  List<ProgressEntry> history = [];
  bool onboarded = false;
  bool soundOn = true;
  bool vibrateOn = true;
  UserAccount? user;
  FitnessProfile? profile;

  bool get isLoggedIn => user != null;
  bool get needsPersonalization => isLoggedIn && !(profile?.completed ?? false);

  Future<void> init() async {
    onboarded = await _repo.getOnboarded();
    soundOn = await _repo.getBool('soundOn', true);
    vibrateOn = await _repo.getBool('vibrateOn', true);
    history = await _repo.loadHistory();
    user = await _auth.currentUser();
    if (user != null) profile = await _auth.getProfile(user!.email);
    notifyListeners();
  }

  Future<void> _loadProfile() async {
    if (user != null) profile = await _auth.getProfile(user!.email);
  }

  Future<void> saveProfile(FitnessProfile p) async {
    final u = user;
    if (u == null) return;
    await _auth.saveProfile(u.email, p);
    profile = p;
    if (p.name.isNotEmpty) user = u.copyWith(name: p.name);
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    onboarded = true;
    await _repo.setOnboarded(true);
    notifyListeners();
  }

  // ---- Auth ----
  Future<AuthResult> signUp(String name, String email, String password) async {
    final r = await _auth.signUp(name, email, password);
    if (r.ok) {
      user = r.user;
      await _loadProfile();
      notifyListeners();
    }
    return r;
  }

  Future<AuthResult> login(String email, String password) async {
    final r = await _auth.login(email, password);
    if (r.ok) {
      user = r.user;
      await _loadProfile();
      notifyListeners();
    }
    return r;
  }

  Future<AuthResult> continueWithGoogle() async {
    final r = await _auth.continueWithGoogle();
    if (r.ok) {
      user = r.user;
      await _loadProfile();
      notifyListeners();
    }
    return r;
  }

  Future<void> logout() async {
    await _auth.logout();
    user = null;
    profile = null;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, int? avatarIndex}) async {
    final u = user;
    if (u == null) return;
    await _auth.updateProfile(u.email, name: name, avatarIndex: avatarIndex);
    user = u.copyWith(name: name, avatarIndex: avatarIndex);
    notifyListeners();
  }

  // ---- Settings ----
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

  // ---- Progress ----
  Future<void> recordCompletion(ProgressEntry entry) async {
    history = [entry, ...history];
    await _repo.saveHistory(history);
    notifyListeners();
  }

  int get totalWorkouts => history.length;
  int get totalMinutes =>
      (history.fold<int>(0, (sum, e) => sum + e.durationSec) / 60).round();

  // ---- Weekly goal ----
  int get weeklyTarget => (profile?.workoutDays.length ?? 3).clamp(1, 7);

  /// Monday→Sunday of the current week.
  List<DateTime> get currentWeek {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  /// yyyy-mm-dd strings of days this week that have a completed workout.
  Set<String> get completedDatesThisWeek {
    final week = currentWeek.map((d) => _ymd(d)).toSet();
    return history
        .map((e) => e.dateIso.split('T').first)
        .where(week.contains)
        .toSet();
  }

  int get completedThisWeek => completedDatesThisWeek.length;

  String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
