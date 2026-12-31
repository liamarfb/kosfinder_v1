import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/kos.dart';

class KosFailure implements Exception {
  final String message;
  const KosFailure(this.message);

  @override
  String toString() => message;
}

abstract class KosRepository {
  Future<List<Kos>> fetchAllKos();

  Future<Kos> createKos(Kos kos) {
    throw UnimplementedError('createKos belum diimplementasikan');
  }

  Future<Kos> updateKos(Kos kos) {
    throw UnimplementedError('updateKos belum diimplementasikan');
  }

  Future<void> deleteKos(String kosId) {
    throw UnimplementedError('deleteKos belum diimplementasikan');
  }
}

class SupabaseKosRepository implements KosRepository {
  final SupabaseClient _client;

  SupabaseKosRepository(this._client);

  @override
  Future<List<Kos>> fetchAllKos() async {
    try {
      final rows = await _client
          .from('kos')
          .select()
          .order('created_at', ascending: false);

      return (rows as List<dynamic>)
          .map((row) => Kos.fromJson(Map<String, dynamic>.from(row as Map)))
          .toList();
    } on PostgrestException catch (e) {
      throw KosFailure('Gagal memuat data kos dari server: ${e.message}');
    }
  }

  @override
  Future<Kos> createKos(Kos kos) async {
    try {
      final rows = await _client
          .from('kos')
          .insert(kos.toInsertMap())
          .select();

      final list = rows as List<dynamic>;
      if (list.isEmpty) {
        throw const KosFailure('Gagal menyimpan kos. Pastikan Anda sudah login sebagai pemilik.');
      }
      return Kos.fromJson(Map<String, dynamic>.from(list.first as Map));
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const KosFailure('Akses ditolak oleh RLS: silakan login sebagai pemilik.');
      }
      throw KosFailure('Gagal menambah kos: ${e.message}');
    } on KosFailure {
      rethrow;
    } catch (_) {
      throw const KosFailure('Gagal terhubung ke server saat menambah kos.');
    }
  }

  @override
  Future<Kos> updateKos(Kos kos) async {
    try {
      final rows = await _client
          .from('kos')
          .update(kos.toUpdateMap())
          .eq('id', kos.id)
          .select();

      final list = rows as List<dynamic>;
      if (list.isEmpty) {
        throw const KosFailure(
          'Akses ditolak: Anda hanya dapat mengubah kos milik Anda sendiri.',
        );
      }
      return Kos.fromJson(Map<String, dynamic>.from(list.first as Map));
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const KosFailure(
          'Akses ditolak oleh RLS: Anda tidak berhak mengubah kos milik orang lain.',
        );
      }
      throw KosFailure('Gagal mengubah kos: ${e.message}');
    } on KosFailure {
      rethrow;
    } catch (_) {
      throw const KosFailure('Gagal terhubung ke server saat mengubah kos.');
    }
  }

  @override
  Future<void> deleteKos(String kosId) async {
    try {
      final rows = await _client
          .from('kos')
          .delete()
          .eq('id', kosId)
          .select();

      final list = rows as List<dynamic>;
      if (list.isEmpty) {
        throw const KosFailure(
          'Akses ditolak: Anda hanya dapat menghapus kos milik Anda sendiri.',
        );
      }
    } on PostgrestException catch (e) {
      if (e.code == '42501') {
        throw const KosFailure(
          'Akses ditolak oleh RLS: Anda tidak berhak menghapus kos milik orang lain.',
        );
      }
      throw KosFailure('Gagal menghapus kos: ${e.message}');
    } on KosFailure {
      rethrow;
    } catch (_) {
      throw const KosFailure('Gagal terhubung ke server saat menghapus kos.');
    }
  }
}
