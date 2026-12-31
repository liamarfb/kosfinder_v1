# KosFinder (Versi 1.0)

Aplikasi mobile pencarian dan pengelolaan kos sekitar kampus Undiksha Singaraja, dibangun dengan **Flutter**, **Provider**, dan **Supabase** (Worksheet 11b).

- **Identitas SE:** `2415051087 - Liam Arta Febrio` (Kelas `4 - PTI - IKI`)
- **Dokumen Proyek:** `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/TASKS.md`, `AGENTS.md`

## Cara Menjalankan (Tanpa Menulis Key di Kode)
`SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca dari `--dart-define` saat menjalankan aplikasi. **Jangan pernah** menuliskan key asli di kode, chat, atau commit ke Git.

Contoh perintah menjalankan dengan nilai **palsu** (ganti dengan nilai asli proyek Supabase Anda di terminal lokal):

```bash
flutter run --dart-define=SUPABASE_URL=https://CONTOH-PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=CONTOH_ANON_KEY_PALSU
```

Untuk menjalankan di Chrome saat pengembangan:
```bash
flutter run -d chrome --dart-define=SUPABASE_URL=https://CONTOH-PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=CONTOH_ANON_KEY_PALSU
```

## Pengujian
```bash
flutter analyze
flutter test
```
