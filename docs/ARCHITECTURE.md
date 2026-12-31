# ARCHITECTURE — KosFinder (Versi 1.0)

## 1. Pola Arsitektur & Komponen
Menggunakan arsitektur sederhana 4 lapis: **`Screen -> Provider -> Repository -> Supabase`**.

| Komponen | Lokasi | Tanggung Jawab | Story Terkait |
|---|---|---|---|
| **Model** | `lib/models/kos.dart` | Struktur data `Kos` (`fromJson`, `toInsertMap`, `toUpdateMap`) & validasi field | `US01`–`US07` |
| **Helper** | `lib/utils/kos_filter.dart`, `format_rupiah.dart` | Fungsi murni pencarian case-insensitive, filter harga/tipe/fasilitas AND, format `Rp900.000/bulan` | `US01`–`US03`, `US07` |
| **Config** | `lib/config/supabase_config.dart` | Membaca `SUPABASE_URL` & `SUPABASE_ANON_KEY` via `String.fromEnvironment` (`--dart-define`) | `US01`–`US07` |
| **Repository** | `lib/repositories/kos_repository.dart`, `auth_repository.dart` | Akses langsung ke Supabase (query `kos`, CRUD, Auth register/login/logout) dengan kontrak abstrak agar mudah di-mock di unit test | `US01`, `US04`–`US07` |
| **Provider** | `lib/providers/kos_provider.dart`, `auth_provider.dart` | State `ChangeNotifier` (loading/error/data, search/filter, session pemilik, aksi CRUD) | `US01`–`US07` |
| **Screen & Widget** | `lib/screens/`, `lib/widgets/` | Antarmuka Flutter responsif & bersih tanpa memanggil Supabase langsung | `US01`–`US07` |

## 2. Daftar Layar & Alur Navigasi
1. **`KosListScreen` (Home — `US01`, `US02`, `US03`, `US07`):** Daftar kos publik urut terbaru, kolom pencarian area/nama, tombol filter (harga maks, tipe kos, fasilitas AND), badge `"Penuh"` bila kamar `0`, ikon `(i)` ke About, serta tombol Masuk / Kos Saya di AppBar.
2. **`KosDetailScreen` (`US01`, `US07`):** Menampilkan detail lengkap kos (nama, area, alamat, harga Rupiah, tipe, fasilitas, deskripsi, status kamar).
3. **`AboutScreen` (Aturan SE):** Menampilkan deskripsi singkat KosFinder versi 1 dan identitas **`2415051087 - Liam Arta Febrio`**.
4. **`AuthScreen` (`US04`):** Form Daftar & Masuk pemilik (Email + Password min. 6 karakter).
5. **`MyKosScreen` (`US04`, `US05`, `US06`, `US07`):** Khusus pemilik login; menampilkan daftar kos miliknya sendiri, tombol Tambah Kos, Ubah, Hapus (dengan dialog konfirmasi), dan Logout.
6. **`KosFormScreen` (`US05`, `US06`, `US07`):** Form tambah/ubah kos dengan validasi input (nama/area/alamat/tipe wajib, harga bulat `>= 100000`, kamar bulat `>= 0`).

Alur: `KosListScreen` → `KosDetailScreen` | `AboutScreen` | `AuthScreen` → `MyKosScreen` → `KosFormScreen`.

## 3. Rencana Database (Supabase PostgreSQL)
Tabel tunggal **`public.kos`** (solusi paling sederhana sesuai PRD):

| Kolom | Tipe | Aturan / Keterangan |
|---|---|---|
| `id` | `uuid` (PK, default `gen_random_uuid()`) | ID unik kos |
| `owner_id` | `uuid` (FK → `auth.users(id)` `ON DELETE CASCADE`, NOT NULL) | ID pemilik pembuat kos |
| `nama` | `text` NOT NULL | Nama kos |
| `area` | `text` NOT NULL | Area sekitar kampus (mis. Banyuning) |
| `alamat` | `text` NOT NULL | Alamat lengkap |
| `harga` | `integer` NOT NULL `CHECK (harga >= 100000)` | Harga bulanan (angka Rupiah, bukan teks) |
| `tipe_kos` | `text` NOT NULL `CHECK (tipe_kos IN ('Putra','Putri','Campur'))` | Kategori penghuni |
| `fasilitas` | `text[]` NOT NULL DEFAULT `'{}'` | Daftar fasilitas (WiFi, AC, KM Dalam, Parkir, Dapur) |
| `deskripsi` | `text` NOT NULL DEFAULT `''` | Keterangan tambahan (opsional) |
| `kamar_tersedia` | `integer` NOT NULL DEFAULT `1` `CHECK (kamar_tersedia >= 0)` | Jumlah kamar (`0` = Penuh) |
| `created_at` | `timestamptz` NOT NULL DEFAULT `now()` | Waktu dibuat (untuk urutan terbaru) |
| `updated_at` | `timestamptz` NOT NULL DEFAULT `now()` | Waktu diperbarui |

**Aturan Akses (Row Level Security — `supabase/migrations/001_init.sql`):**
- **SELECT:** Diizinkan untuk semua (`anon` & `authenticated`) agar pencari tanpa login dapat melihat daftar/detail.
- **INSERT:** Hanya pengguna `authenticated` dengan syarat `auth.uid() = owner_id`.
- **UPDATE:** Hanya pengguna `authenticated` yang `auth.uid() = owner_id` (keduanya pada `USING` dan `WITH CHECK`).
- **DELETE:** Hanya pengguna `authenticated` yang `auth.uid() = owner_id`.

## 4. Konfigurasi & Rilis
- **Konfigurasi:** `SUPABASE_URL` dan `SUPABASE_ANON_KEY` disuntikkan saat run/build via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`. File `.env` diabaikan di `.gitignore`.
- **Rilis:** Build APK lewat `flutter build apk --release --dart-define=...` (atau `--debug` jika signing release belum dikonfigurasi), beri tag Git `v0.1.0`, lalu unggah APK ke **GitHub Releases** (file APK tidak di-commit ke repository).

## 5. Daftar Package Minimal
| Package | Alasan | Story Terkait |
|---|---|---|
| `provider` | State management sederhana & mudah diuji sesuai `AGENTS.md` | `US01`–`US07` |
| `supabase_flutter` | Klien resmi PostgreSQL, Auth Email/Password, dan RLS Supabase | `US01`, `US04`–`US07` |
