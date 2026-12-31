import 'dart:async';
import 'package:flutter/foundation.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  StreamSubscription<AuthUser?>? _sub;

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._repository) {
    _currentUser = _repository.currentUser;
    _sub = _repository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  AuthUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email wajib diisi.';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(trimmed)) return 'Format email tidak valid.';
    return null;
  }

  static String? validatePassword(String? value) {
    final pwd = value ?? '';
    if (pwd.isEmpty) return 'Password wajib diisi.';
    if (pwd.length < 6) return 'Password minimal 6 karakter.';
    return null;
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    final emailErr = validateEmail(email);
    final pwdErr = validatePassword(password);
    if (emailErr != null || pwdErr != null) {
      _error = emailErr ?? pwdErr;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _repository.signUp(email: email, password: password);
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Pendaftaran gagal. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final emailErr = validateEmail(email);
    final pwdErr = validatePassword(password);
    if (emailErr != null || pwdErr != null) {
      _error = emailErr ?? pwdErr;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _repository.signIn(email: email, password: password);
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Login gagal. Periksa koneksi internet Anda.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.signOut();
      _currentUser = null;
    } catch (_) {
      _error = 'Gagal logout. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
