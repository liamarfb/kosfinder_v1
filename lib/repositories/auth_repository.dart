import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUser {
  final String id;
  final String email;

  const AuthUser({required this.id, required this.email});
}

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);

  @override
  String toString() => message;
}

abstract class AuthRepository {
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;
  Future<AuthUser> signUp({required String email, required String password});
  Future<AuthUser> signIn({required String email, required String password});
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;

  SupabaseAuthRepository(this._client);

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email ?? '');
  }

  @override
  AuthUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<AuthUser?> get authStateChanges =>
      _client.auth.onAuthStateChange.map((event) => _mapUser(event.session?.user));

  String _friendlyAuthError(AuthException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('already registered') || msg.contains('already exists')) {
      return 'Email sudah terdaftar. Silakan masuk dengan akun tersebut.';
    }
    if (msg.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Email belum dikonfirmasi. Periksa inbox atau pengaturan Auth Supabase.';
    }
    return 'Autentikasi gagal: ${e.message}';
  }

  @override
  Future<AuthUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(response.user);
      if (user == null) {
        throw const AuthFailure('Pendaftaran gagal. Silakan coba lagi.');
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyAuthError(e));
    } catch (_) {
      throw const AuthFailure('Gagal terhubung ke server autentikasi. Periksa koneksi internet.');
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(response.user);
      if (user == null) {
        throw const AuthFailure('Login gagal. Silakan coba lagi.');
      }
      return user;
    } on AuthException catch (e) {
      throw AuthFailure(_friendlyAuthError(e));
    } catch (_) {
      throw const AuthFailure('Gagal terhubung ke server autentikasi. Periksa koneksi internet.');
    }
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
