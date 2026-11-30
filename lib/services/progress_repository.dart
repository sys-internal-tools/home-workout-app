import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/progress_entry.dart';

/// Local persistence backed by shared_preferences (swap for SQLite later if the
/// history grows large).
class ProgressRepository {
  static const _kHistory = 'history_v1';
  static const _kOnboarded = 'onboarded_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> getOnboarded() async => (await _prefs).getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded(bool v) async => (await _prefs).setBool(_kOnboarded, v);

  Future<bool> getBool(String key, bool fallback) async =>
      (await _prefs).getBool(key) ?? fallback;
  Future<void> setBool(String key, bool v) async => (await _prefs).setBool(key, v);

  Future<List<ProgressEntry>> loadHistory() async {
    final raw = (await _prefs).getString(_kHistory);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => ProgressEntry.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveHistory(List<ProgressEntry> history) async {
    final raw = jsonEncode(history.map((e) => e.toMap()).toList());
    await (await _prefs).setString(_kHistory, raw);
  }
}
