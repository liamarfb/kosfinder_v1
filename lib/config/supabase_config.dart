class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => validate(url: url, anonKey: anonKey) == null;

  /// Mengembalikan pesan error Bahasa Indonesia jika konfigurasi tidak valid,
  /// atau null jika valid.
  static String? validate({required String url, required String anonKey}) {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    if (trimmedUrl.isEmpty || trimmedKey.isEmpty) {
      return 'Konfigurasi Supabase belum diisi. Jalankan aplikasi dengan '
          '--dart-define=SUPABASE_URL=... dan --dart-define=SUPABASE_ANON_KEY=...';
    }
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null || !uri.hasScheme || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return 'SUPABASE_URL tidak valid. Harus diawali https://';
    }
    if (trimmedKey.toLowerCase().contains('service_role')) {
      return 'Dilarang memakai service_role key di aplikasi klien. Gunakan anon/publishable key.';
    }
    return null;
  }
}
