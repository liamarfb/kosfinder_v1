# AGENTS.md — Aturan Kerja Agen AI (KosFinder)

## 1. Konteks Proyek & Dokumen Acuan
- **Aplikasi:** KosFinder (Pencarian & Pengelolaan Kos sekitar kampus Undiksha Singaraja).
- **Identitas SE (wajib tampil di halaman About):** `2415051087 - Liam Arta Febrio`.
- **Dokumen Acuan Wajib:** `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan `docs/TASKS.md`. Jangan membuat fitur di luar dokumen tersebut.

## 2. Cara Kerja
- **Satu task per permintaan:** Kerjakan hanya 1 ID task (`T01`, `T02`, ...) dalam satu siklus.
- **Batas file:** Jangan mengubah file di luar daftar file yang disebutkan pada task aktif.
- **Perencanaan:** Rencanakan dan jelaskan dulu sebelum perubahan besar; selalu pilih solusi paling sederhana yang memenuhi PRD.
- **Dependency:** Jangan menambah package baru di `pubspec.yaml` tanpa persetujuan eksplisit SE.

## 3. Teknologi
- **Frontend:** Flutter (Dart), state management menggunakan `provider`.
- **Backend:** Supabase (`supabase_flutter`: PostgreSQL, Auth Email/Password, Row Level Security).

## 4. Aturan Keamanan
- Tidak boleh ada API key, URL rahasia, password, atau file `.env` di dalam kode, dokumen, chat, maupun riwayat Git.
- Konfigurasi Supabase wajib dibaca dari `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`).
- **`service_role` key tidak pernah boleh dipakai** di aplikasi Flutter.
- Seluruh hak akses tulis (tambah/ubah/hapus kos) **wajib ditegakkan di backend** menggunakan Row Level Security (RLS) Supabase, bukan hanya menyembunyikan tombol di UI.

## 5. Aturan Git
- Satu task atau satu dokumen = satu commit.
- Format pesan commit wajib menyebut ID, contoh: `T07: filter harga (US03-AC1)` atau `docs: tambah PRD`.
- Commit & push hanya dilakukan **setelah SE memeriksa dan menyetujui** hasil.

## 6. Definition of Done (DoD)
Setiap task dianggap selesai hanya jika:
1. Semua Acceptance Criteria (AC) terkait terpenuhi.
2. Unit test untuk logika baru ditulis dan lulus (`flutter test`).
3. `flutter analyze` bersih (0 error).
4. Aplikasi dijalankan di device/emulator lokal untuk dicoba SE.
5. Agen melaporkan ringkasan singkat (file berubah, cara uji, risiko, dan hal yang belum diuji).
