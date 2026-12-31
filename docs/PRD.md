# PRD — KosFinder (Versi 1.0)

## 1. Masalah dan Tujuan Terukur
- **Masalah:** Informasi kos di sekitar kampus Undiksha Singaraja (*Banyuning, Penarukan, Kampung Baru, Kaliuntu, Jinengdalem*) tersebar di media sosial dan grup pesan sehingga pencari sulit membandingkan harga (Rp500.000–Rp3.000.000/bulan), tipe kos, fasilitas, dan ketersediaan kamar, sementara pemilik sulit memperbarui data secara terpusat.
- **Tujuan Terukur:**
  1. 100% daftar kos dimuat dari backend nyata (Supabase) dalam `< 3 detik` pada koneksi normal.
  2. Pencari dapat menemukan dan membandingkan kos berdasarkan area, harga maksimal, tipe kos, dan fasilitas tanpa login.
  3. 100% aksi ubah/hapus kos oleh pemilik lain ditolak oleh backend (Row Level Security Supabase).
  4. Rilis APK Android `v0.1.0` terpasang dan lulus seluruh skenario uji terima (`docs/test-plan.md`).

## 2. Pengguna
- **Pencari Kos:** Mahasiswa Undiksha Singaraja dan masyarakat umum. Mengakses daftar, pencarian, filter, detail kos, dan halaman About **tanpa login**.
- **Pemilik Kos:** Pengelola kos sekitar kampus yang mendaftar dan masuk dengan **Email & Password** (Supabase Auth) untuk mengelola data kos miliknya sendiri.

## 3. Scope Versi 1
- **Masuk (In-Scope):**
  - **Slice 1:** Daftar kos (urut terbaru) & halaman detail kos (nama, area, alamat, harga angka Rupiah, tipe Putra/Putri/Campur, fasilitas [WiFi, AC, KM Dalam, Parkir, Dapur], deskripsi, jumlah kamar tersedia) + halaman About (`2415051087 - Liam Arta Febrio`).
  - **Slice 2:** Pencarian area/nama (*case-insensitive*) & filter harga maksimal, tipe kos, serta fasilitas (logika **AND**).
  - **Slice 3:** Register, login, dan logout pemilik via Supabase Auth (Email valid + Password min. 6 karakter).
  - **Slice 4:** Halaman **Kos Saya** khusus pemilik login untuk tambah, ubah, dan hapus kos miliknya sendiri (dengan dialog konfirmasi hapus).
  - **Slice 5 (Bonus):** Pembaruan jumlah kamar tersedia (`>= 0`); kos dengan kamar `0` tetap tampil di daftar pencari dengan label **"Penuh"**.
- **TIDAK Masuk (Out-of-Scope):** Pembayaran online, chat, kontak telepon/WA, ulasan & rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, dan peta/GPS.

## 4. Non-Functional Requirements (NFR)
- **Keamanan:** Hak akses tulis (insert/update/delete) ditegakkan di backend lewat **RLS Supabase**, bukan hanya menyembunyikan tombol UI. Key/password/service_role tidak pernah masuk kode atau repository; konfigurasi memakai `--dart-define`.
- **Keandalan:** Saat offline atau koneksi ke Supabase gagal, aplikasi menampilkan pesan error Bahasa Indonesia dan tombol **Coba Lagi** tanpa crash.
- **Kemudahan Pakai:** Seluruh teks UI, validasi form, dan pesan error berbahasa Indonesia; form menolak input tidak valid sebelum dikirim.
- **Performa:** Muat daftar kos `< 3 detik` pada koneksi normal; filter dan pencarian merespons instan.
- **Privasi:** Hanya menyimpan email autentikasi pemilik di Supabase Auth; tidak mengumpulkan KTP, nomor telepon, atau lokasi GPS.

## 5. User Stories
- **US01 (Slice 1):** Sebagai pencari kos, saya ingin melihat daftar kos terbaru dan membuka halaman detailnya, agar saya dapat membandingkan informasi kos dengan cepat.
- **US02 (Slice 2):** Sebagai pencari kos, saya ingin mencari kos berdasarkan area atau nama tanpa memperhatikan huruf kapital, agar saya menemukan kos di lokasi sekitar kampus yang diinginkan.
- **US03 (Slice 2):** Sebagai pencari kos, saya ingin menyaring kos berdasarkan harga maksimal, tipe kos, dan beberapa fasilitas sekaligus, agar hasil sesuai anggaran dan kebutuhan saya.
- **US04 (Slice 3):** Sebagai pemilik kos, saya ingin mendaftar, masuk, dan keluar menggunakan email dan password, agar saya dapat mengelola data kos saya secara aman.
- **US05 (Slice 4):** Sebagai pemilik kos yang sudah login, saya ingin menambah kos baru dengan validasi data, agar informasi kos saya akurat saat tampil ke pencari.
- **US06 (Slice 4):** Sebagai pemilik kos yang sudah login, saya ingin mengubah dan menghapus hanya kos milik saya di halaman Kos Saya, agar data kos saya tetap terkendali dan aman dari pemilik lain.
- **US07 (Slice 5 — Bonus):** Sebagai pemilik kos, saya ingin memperbarui jumlah kamar tersedia, agar pencari langsung melihat jumlah kamar terbaru atau status "Penuh" saat kamar habis.

## 6. Acceptance Criteria (Given / When / Then)
- **US01-AC1 (Data tampil & detail):** Given data kos tersedia di Supabase, When pencari membuka aplikasi dan mengetuk satu kos, Then daftar kos tampil urut terbaru dan halaman detail menampilkan nama, area, alamat, harga (Rupiah), tipe, fasilitas, deskripsi, dan kamar tersedia.
- **US01-AC2 (Data kosong):** Given tabel kos di Supabase kosong, When pencari membuka daftar kos, Then tampil pesan "Belum ada data kos tersedia" tanpa crash.
- **US01-AC3 (Koneksi gagal):** Given perangkat tidak terhubung internet, When pencari memuat daftar kos, Then tampil pesan gagal memuat koneksi beserta tombol "Coba Lagi" tanpa crash.
- **US02-AC1 (Pencarian case-insensitive):** Given terdapat kos di area "Singaraja", When pencari mengetik "singaraja" atau "Singaraja", Then kedua pencarian menampilkan daftar kos yang sama.
- **US02-AC2 (Hasil pencarian kosong):** Given tidak ada kos di area "Denpasar", When pencari mencari "Denpasar", Then tampil pesan "Kos tidak ditemukan sesuai pencarian/filter".
- **US03-AC1 (Filter harga, tipe, fasilitas AND):** Given ada kos Rp900.000 (Putra, WiFi+AC) dan Rp2.500.000 (Putra, WiFi+AC), When pencari menyaring harga maks Rp2.000.000 + Putra + WiFi & AC, Then kos Rp900.000 tampil dan Rp2.500.000 tidak tampil.
- **US03-AC2 (Filter fasilitas AND tidak cocok):** Given kos hanya punya WiFi tanpa AC, When pencari memilih filter WiFi dan AC sekaligus, Then kos tersebut tidak tampil dan muncul pesan hasil kosong jika tidak ada yang cocok.
- **US04-AC1 (Register, login, logout):** Given pengguna belum masuk, When pemilik mendaftar/masuk dengan email valid dan password >= 6 karakter lalu logout, Then sesi pemilik aktif saat login, halaman Kos Saya dapat diakses, dan pencari tanpa login tetap bisa melihat daftar publik.
- **US04-AC2 (Input auth tidak valid):** Given pemilik mengisi email tidak valid atau password < 6 karakter / salah, When menekan Daftar/Masuk, Then proses ditolak dan tampil pesan error Bahasa Indonesia yang jelas.
- **US05-AC1 (Tambah kos valid):** Given pemilik sudah login, When mengisi nama, area, alamat, tipe kos, harga >= 100000, kamar >= 0 lalu simpan, Then kos tersimpan di Supabase dengan `owner_id` milik pemilik tersebut dan tampil di daftar.
- **US05-AC2 (Validasi form kos):** Given pemilik mengosongkan field wajib, mengisi harga < 100000 / bukan angka, atau kamar < 0, When menekan Simpan, Then penyimpanan ditolak dan pesan validasi tampil pada field terkait.
- **US06-AC1 (Ubah kos milik sendiri):** Given Pemilik A membuka halaman Kos Saya, When mengubah harga atau fasilitas kos miliknya lalu simpan, Then data terbarui di Supabase dan langsung terlihat di daftar publik.
- **US06-AC2 (Hapus kos milik sendiri dengan konfirmasi):** Given Pemilik A menekan Hapus pada kos miliknya, When muncul dialog konfirmasi dan Pemilik A memilih Hapus, Then kos terhapus dari Supabase dan hilang dari daftar.
- **US06-AC3 (Pemilik lain ditolak di backend RLS):** Given Pemilik B sudah login, When Pemilik B mencoba mengubah atau menghapus kos milik Pemilik A (baik lewat UI maupun permintaan langsung ke Supabase), Then backend Supabase (RLS) menolak aksi tersebut dan data kos Pemilik A tidak berubah.
- **US07-AC1 (Update kamar & status Penuh):** Given Pemilik A mengubah `kamar_tersedia` kosnya menjadi `0`, When pencari membuka daftar dan detail kos tersebut, Then kos tetap tampil dengan badge **"Penuh"** (dan jika diubah ke `3`, tampil **"3 kamar tersedia"**).
- **US07-AC2 (Validasi kamar negatif):** Given Pemilik A menginput jumlah kamar `-1` atau teks non-angka, When menekan Simpan, Then sistem menolak dan menampilkan pesan validasi.

## 7. Keputusan Klarifikasi Akhir (Tidak Ada Ambiguitas Tersisa)
1. **Format tampilan harga:** Diformat `Rp900.000/bulan` (pemisah ribuan titik tanpa desimal).
2. **Halaman About:** Diakses melalui ikon info `(i)` di AppBar utama dan menampilkan `2415051087 - Liam Arta Febrio`.
