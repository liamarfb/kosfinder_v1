import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';

class _FakeAuthRepository implements AuthRepository {
  final _ctrl = StreamController<AuthUser?>.broadcast();
  final Map<String, String> _accounts = {};
  AuthUser? _user;

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get authStateChanges => _ctrl.stream;

  @override
  Future<AuthUser> signUp({required String email, required String password}) async {
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthFailure('Email sudah terdaftar. Silakan masuk dengan akun tersebut.');
    }
    _accounts[key] = password;
    _user = AuthUser(id: 'uid-$key', email: key);
    _ctrl.add(_user);
    return _user!;
  }

  @override
  Future<AuthUser> signIn({required String email, required String password}) async {
    final key = email.trim().toLowerCase();
    if (_accounts[key] != password) {
      throw const AuthFailure('Email atau password salah.');
    }
    _user = AuthUser(id: 'uid-$key', email: key);
    _ctrl.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _ctrl.add(null);
  }

  void dispose() => _ctrl.close();
}

void main() {
  group('AuthProvider (US04-AC1, US04-AC2)', () {
    test('US04-AC1: register, logout, dan login berhasil memperbarui state', () async {
      final repo = _FakeAuthRepository();
      final auth = AuthProvider(repo);

      expect(auth.isLoggedIn, isFalse);

      final regOk = await auth.register(email: 'pemilikA@kos.id', password: 'password123');
      expect(regOk, isTrue);
      expect(auth.isLoggedIn, isTrue);
      expect(auth.currentUser?.email, 'pemilika@kos.id');

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);
      expect(auth.currentUser, isNull);

      final loginOk = await auth.login(email: 'pemilikA@kos.id', password: 'password123');
      expect(loginOk, isTrue);
      expect(auth.isLoggedIn, isTrue);

      auth.dispose();
      repo.dispose();
    });

    test('US04-AC2: menolak email tidak valid, password < 6 karakter, dan kredensial salah', () async {
      final repo = _FakeAuthRepository();
      final auth = AuthProvider(repo);

      expect(await auth.register(email: 'bukan-email', password: 'password123'), isFalse);
      expect(auth.error, contains('Format email tidak valid'));

      expect(await auth.register(email: 'owner@kos.id', password: '123'), isFalse);
      expect(auth.error, contains('minimal 6 karakter'));

      expect(await auth.login(email: 'owner@kos.id', password: 'salahpassword'), isFalse);
      expect(auth.error, contains('Email atau password salah'));

      auth.dispose();
      repo.dispose();
    });
  });
}
