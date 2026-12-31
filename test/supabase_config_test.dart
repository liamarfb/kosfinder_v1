import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/config/supabase_config.dart';

void main() {
  group('SupabaseConfig.validate', () {
    test('menerima URL https dan anon key non-kosong', () {
      final err = SupabaseConfig.validate(
        url: 'https://contoh-project.supabase.co',
        anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.dummy',
      );
      expect(err, isNull);
    });

    test('menolak jika URL atau anon key kosong', () {
      expect(SupabaseConfig.validate(url: '', anonKey: 'abc'), isNotNull);
      expect(SupabaseConfig.validate(url: 'https://contoh.supabase.co', anonKey: ''), isNotNull);
    });

    test('menolak format URL tanpa skema http/https', () {
      final err = SupabaseConfig.validate(
        url: 'contoh.supabase.co',
        anonKey: 'dummy_key',
      );
      expect(err, contains('SUPABASE_URL tidak valid'));
    });

    test('menolak indikasi service_role key', () {
      final err = SupabaseConfig.validate(
        url: 'https://contoh.supabase.co',
        anonKey: 'my_service_role_secret',
      );
      expect(err, contains('service_role'));
    });
  });
}
