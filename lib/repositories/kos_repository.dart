import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/kos.dart';

abstract class KosRepository {
  Future<List<Kos>> fetchAllKos();
}

class SupabaseKosRepository implements KosRepository {
  final SupabaseClient _client;

  SupabaseKosRepository(this._client);

  @override
  Future<List<Kos>> fetchAllKos() async {
    final rows = await _client
        .from('kos')
        .select()
        .order('created_at', ascending: false);

    return (rows as List<dynamic>)
        .map((row) => Kos.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }
}
