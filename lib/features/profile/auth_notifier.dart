import 'package:flutter/foundation.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/token_storage.dart';
import 'package:meal_planner/features/profile/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthStatus { checking, signedOut, signedIn }

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository, this._storage, this._prefs);

  static const _emailKey = 'user_email';

  final AuthRepository _repository;
  final TokenStorage _storage;
  final SharedPreferences _prefs;

  AuthStatus _status = AuthStatus.checking;
  String? _email;

  AuthStatus get status => _status;
  String? get email => _email;

  Future<void> restore() async {
    final token = await _storage.read();
    _email = _prefs.getString(_emailKey);
    _status = token == null ? AuthStatus.signedOut : AuthStatus.signedIn;
    notifyListeners();
  }

  Future<ApiException?> login(String email, String password) async {
    try {
      final token = await _repository.login(email, password);
      await _storage.write(token);
      await _prefs.setString(_emailKey, email);
      _email = email;
      _status = AuthStatus.signedIn;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e;
    }
  }

  Future<void> logout() async {
    await _storage.clear();
    await _prefs.remove(_emailKey);
    _email = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }
}