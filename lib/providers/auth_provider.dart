import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalProfile {
  const LocalProfile({
    required this.id,
    required this.name,
    required this.email,
  });
  final String id;
  final String name;
  final String email;
}

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._prefs, this._onProfileChanged);

  final SharedPreferences _prefs;
  final Future<void> Function(String id) _onProfileChanged;
  final List<Map<String, dynamic>> _profiles = [];
  LocalProfile? current;
  bool busy = false;
  String? error;

  bool get isSignedIn => current != null;

  Future<void> restoreSession() async {
    final raw = _prefs.getString('local_profiles');
    if (raw != null) {
      try {
        _profiles.addAll(
          (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>(),
        );
      } catch (_) {
        _profiles.clear();
      }
    }
    final id = _prefs.getString('active_profile');
    if (id == null) return;
    if (id == 'guest') {
      current = const LocalProfile(id: 'guest', name: 'Гость', email: '');
      await _onProfileChanged('guest');
      return;
    }
    final profile = _profiles.where((item) => item['id'] == id).firstOrNull;
    if (profile == null) {
      await _prefs.remove('active_profile');
      return;
    }
    current = _asProfile(profile);
    await _onProfileChanged(id);
  }

  Future<bool> register(String name, String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if (name.trim().length < 2 ||
        !_validEmail(normalized) ||
        password.length < 6) {
      error = 'Укажи имя, корректную почту и пароль от 6 символов';
      notifyListeners();
      return false;
    }
    if (_profiles.any((profile) => profile['email'] == normalized)) {
      error = 'Аккаунт с такой почтой уже создан на этом устройстве';
      notifyListeners();
      return false;
    }
    final profile = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name.trim(),
      'email': normalized,
      'passwordSalt': '${DateTime.now().microsecondsSinceEpoch}',
    };
    profile['passwordHash'] = _hash(
      password,
      profile['passwordSalt'] as String,
    );
    _profiles.add(profile);
    await _saveProfiles();
    await _activate(profile);
    return true;
  }

  Future<bool> login(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    final profile = _profiles
        .where((item) => item['email'] == normalized)
        .firstOrNull;
    if (profile == null ||
        profile['passwordHash'] !=
            _hash(password, profile['passwordSalt'] as String? ?? 'legacy')) {
      error = 'Почта или пароль не подошли';
      notifyListeners();
      return false;
    }
    await _activate(profile);
    return true;
  }

  Future<void> continueAsGuest() async {
    busy = true;
    notifyListeners();
    try {
      await _onProfileChanged('guest');
      current = const LocalProfile(id: 'guest', name: 'Гость', email: '');
      await _prefs.setString('active_profile', 'guest');
      error = null;
    } catch (_) {
      error = 'Не удалось открыть гостевой профиль. Попробуй ещё раз.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    current = null;
    await _prefs.remove('active_profile');
    await _onProfileChanged('guest');
    notifyListeners();
  }

  LocalProfile _asProfile(Map<String, dynamic> value) => LocalProfile(
    id: value['id'] as String,
    name: value['name'] as String,
    email: value['email'] as String,
  );

  Future<void> _activate(Map<String, dynamic> profile) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      final id = profile['id'] as String;
      await _onProfileChanged(id);
      current = _asProfile(profile);
      await _prefs.setString('active_profile', id);
    } catch (_) {
      error = 'Не удалось открыть профиль. Проверь свободное место и повтори.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _saveProfiles() =>
      _prefs.setString('local_profiles', jsonEncode(_profiles));
  String _hash(String value, String salt) =>
      sha256.convert(utf8.encode('$salt:$value')).toString();
  bool _validEmail(String value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
}
