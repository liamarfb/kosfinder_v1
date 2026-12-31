# KosFinder (v0.1.0)

Aplikasi mobile pencarian dan pengelolaan data kos di sekitar kampus **Undiksha Singaraja** (*Banyuning, Penarukan, Kampung Baru, Kaliuntu, Jinengdalem*), dibangun dengan **Flutter**, **Provider**, dan **Supabase** melalui alur kerja *Vibe Coding Terstruktur* (Worksheet 11b).

- **Software Engineer (SE):** `2415051087 - Liam Arta Febrio` (Kelas `4 - PTI - IKI`, Prodi Pendidikan Teknik Informatika, Universitas Pendidikan Ganesha)
- **Dokumen Proyek:** [PRD](docs/PRD.md) · [Arsitektur](docs/ARCHITECTURE.md) · [Daftar Task](docs/TASKS.md) · [Test Plan](docs/test-plan.md) · [Aturan Agent](AGENTS.md)

---

## Fitur Versi 1 (`v0.1.0`)

1. **Daftar & Detail Kos Publik (Tanpa Login):**
   - Menampilkan daftar kos urut terbaru (`created_at desc`) dengan format harga `Rp900.000/bulan`.
   - Halaman detail menampilkan nama, area, alamat lengkap, harga, tipe kos (`Putra` / `Putri` / `Campur`), fasilitas, deskripsi, dan status kamar.
   - Menangani status daftar kosong dan galat koneksi dengan tombol **Coba Lagi** tanpa crash.
   - Halaman **Tentang Aplikasi** (ikon `i` di AppBar) menampilkan identitas SE.
2. **Pencarian & Filter Multi-Kriteria:**
   - Pencarian area atau nama kos bersifat *case-insensitive*.
   - Filter harga maksimal (preset maupun angka kustom), tipe kos, dan fasilitas (`WiFi`, `AC`, `KM Dalam`, `Parkir`, `Dapur`) dengan logika **AND**.
   - Tombol reset pencarian & filter saat hasil kosong.
3. **Autentikasi Pemilik (Supabase Auth):**
   - Pemilik dapat mendaftar, masuk, dan keluar menggunakan email & password (minimal 6 karakter).
   - Pencari tetap dapat melihat, mencari, dan memfilter kos tanpa perlu login.
4. **Kelola Kos Pemilik (CRUD + Row Level Security):**
   - Halaman khusus **Kos Saya** bagi pemilik yang sudah login untuk menambah, mengubah, dan menghapus kos miliknya (dengan dialog konfirmasi hapus).
   - Keamanan ditegakkan langsung di backend PostgreSQL melalui **Supabase Row Level Security (RLS)** (`auth.uid() = owner_id`) sehingga pemilik lain tidak dapat mengubah atau menghapus data yang bukan miliknya.
5. **Ketersediaan Kamar Real-Time (Bonus Slice 5):**
   - Kontrol cepat `-` / `+` jumlah kamar tersedia di **Kos Saya**.
   - Jika kamar `0`, kos tetap tampil di daftar publik dan halaman detail dengan badge merah **"Penuh"**.

---

## Prasyarat Setup Supabase

1. Buat proyek baru di [Supabase](https://supabase.com) (disarankan region **Singapore**).
2. Buka **SQL Editor** lalu jalankan kedua file migrasi secara berurutan:
   - `supabase/migrations/001_init.sql` (tabel `public.kos`, indeks, aktivasi RLS, dan 4 policy RLS).
   - `supabase/migrations/002_grants.sql` (`GRANT` hak akses tingkat tabel untuk role `anon` dan `authenticated`).
3. Pada **Authentication → Providers → Email**, nonaktifkan *Confirm email* jika ingin menguji beberapa akun pemilik secara cepat.
4. Salin **Project URL** (`https://<project-id>.supabase.co`, tanpa `/rest/v1/`) dan **anon / publishable key** dari **Project Settings → API**.

---

## Cara Menjalankan (Tanpa Menulis Key di Kode)

Konfigurasi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` disuntikkan melalui `--dart-define` saat menjalankan atau mem-build aplikasi. **Jangan pernah** menuliskan key asli, password, atau file `.env` ke dalam kode, chat, maupun commit Git.

> Ganti nilai contoh di bawah dengan URL & key proyek Supabase Anda di terminal lokal.

### Menjalankan di Android / Emulator
```powershell
flutter run "--dart-define=SUPABASE_URL=https://CONTOH-PROJECT.supabase.co" "--dart-define=SUPABASE_ANON_KEY=CONTOH_ANON_KEY_PALSU"
```

### Menjalankan di Chrome (Pengembangan)
```powershell
flutter run -d chrome "--dart-define=SUPABASE_URL=https://CONTOH-PROJECT.supabase.co" "--dart-define=SUPABASE_ANON_KEY=CONTOH_ANON_KEY_PALSU"
```

### Build Release APK (Produksi)
```powershell
flutter build apk --release "--dart-define=SUPABASE_URL=https://CONTOH-PROJECT.supabase.co" "--dart-define=SUPABASE_ANON_KEY=CONTOH_ANON_KEY_PALSU"
```
File hasil build berada di `build/app/outputs/flutter-apk/app-release.apk`. Distribusikan melalui **GitHub Releases** (file `.apk` **tidak** di-commit ke repository Git).

---

## Pengujian & Verifikasi Kualitas

```powershell
flutter analyze
flutter test
```

---

## Batasan Versi 1 (Out of Scope)

Sesuai `docs/PRD.md`, fitur berikut belum termasuk di versi 1:
- Pembayaran / booking online.
- Chat in-app atau integrasi kontak WhatsApp/telepon langsung.
- Rating, ulasan, dan rekomendasi berbasis AI.
- Verifikasi identitas pemilik (KTP), unggah foto kos, dan peta/GPS interaktif.
