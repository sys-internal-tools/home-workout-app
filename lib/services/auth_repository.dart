import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/fitness_profile.dart';
import '../models/user_account.dart';

/// Result of an auth attempt.
class AuthResult {
  final bool ok;
  final String? error;
  final UserAccount? user;
  const AuthResult.success(this.user)
      : ok = true,
        error = null;
  const AuthResult.failure(this.error)
      : ok = false,
        user = null;
}

/// Local-only auth (no backend): accounts and the current session are stored in
/// shared_preferences. Swap for Firebase/Supabase later without touching the UI.
class AuthRepository {
  static const _kAccounts = 'accounts_v1';
  static const _kSession = 'session_email_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<Map<String, dynamic>> _accounts() async {
    final raw = (await _prefs).getString(_kAccounts);
    if (raw == null) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _saveAccounts(Map<String, dynamic> a) async =>
      (await _prefs).setString(_kAccounts, jsonEncode(a));

  Future<AuthResult> signUp(String name, String email, String password) async {
    name = name.trim();
    email = email.trim().toLowerCase();
    if (name.isEmpty) return const AuthResult.failure('Enter your name');
    if (!email.contains('@') || !email.contains('.')) {
      return const AuthResult.failure('Enter a valid email');
    }
    if (password.length < 6) {
      return const AuthResult.failure('Password must be at least 6 characters');
    }
    final a = await _accounts();
    if (a.containsKey(email)) {
      return const AuthResult.failure('An account with that email already exists');
    }
    a[email] = {'name': name, 'password': password, 'avatarIndex': 0};
    await _saveAccounts(a);
    await _setSession(email);
    return AuthResult.success(UserAccount(email: email, name: name));
  }

  Future<AuthResult> login(String email, String password) async {
    email = email.trim().toLowerCase();
    final a = await _accounts();
    final rec = a[email] as Map<String, dynamic>?;
    if (rec == null) return const AuthResult.failure('No account found for that email');
    if (rec['password'] != password) return const AuthResult.failure('Incorrect password');
    await _setSession(email);
    return AuthResult.success(_fromRec(email, rec));
  }

  /// Demo Google sign-in (local only). Real OAuth needs Firebase/Google wiring.
  Future<AuthResult> continueWithGoogle() async {
    const email = 'you@gmail.com';
    const name = 'Google User';
    final a = await _accounts();
    a[email] ??= {'name': name, 'password': '', 'avatarIndex': 2};
    await _saveAccounts(a);
    await _setSession(email);
    return AuthResult.success(_fromRec(email, a[email] as Map<String, dynamic>));
  }

  Future<void> _setSession(String email) async => (await _prefs).setString(_kSession, email);
  Future<void> logout() async => (await _prefs).remove(_kSession);

  Future<UserAccount?> currentUser() async {
    final email = (await _prefs).getString(_kSession);
    if (email == null) return null;
    final rec = (await _accounts())[email] as Map<String, dynamic>?;
    if (rec == null) return null;
    return _fromRec(email, rec);
  }

  Future<void> updateProfile(String email, {String? name, int? avatarIndex}) async {
    final a = await _accounts();
    final rec = a[email] as Map<String, dynamic>?;
    if (rec == null) return;
    if (name != null) rec['name'] = name.trim();
    if (avatarIndex != null) rec['avatarIndex'] = avatarIndex;
    a[email] = rec;
    await _saveAccounts(a);
  }

  UserAccount _fromRec(String email, Map<String, dynamic> rec) => UserAccount(
        email: email,
        name: rec['name'] as String,
        avatarIndex: (rec['avatarIndex'] as num?)?.toInt() ?? 0,
      );

  // ---- Personalization profile (per account) ----
  Future<FitnessProfile> getProfile(String email) async {
    final rec = (await _accounts())[email] as Map<String, dynamic>?;
    final p = rec?['profile'] as Map<String, dynamic>?;
    return p == null ? const FitnessProfile() : FitnessProfile.fromMap(p);
  }

  Future<void> saveProfile(String email, FitnessProfile profile) async {
    final a = await _accounts();
    final rec = a[email] as Map<String, dynamic>?;
    if (rec == null) return;
    rec['profile'] = profile.toMap();
    if (profile.name.isNotEmpty) rec['name'] = profile.name; // keep display name in sync
    a[email] = rec;
    await _saveAccounts(a);
  }
}
