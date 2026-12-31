# Ide: KosFinder

## Pengguna
- **Pencari kos:** Mahasiswa (khususnya sekitar kampus Undiksha Singaraja) dan masyarakat umum yang mencari tempat kos. Pencari dapat melihat daftar, mencari, menyaring, dan membuka detail kos **tanpa perlu login**.
- **Pemilik kos:** Pemilik atau pengelola kos di sekitar kampus yang ingin mempublikasikan dan mengelola informasi kosnya. Pemilik **wajib mendaftar dan masuk** menggunakan email dan password.

## Masalah
- Informasi kos di sekitar kampus Undiksha Singaraja (Banyuning, Penarukan, Kampung Baru, Kaliuntu, Jinengdalem) tersebar di media sosial, grup WhatsApp, dan dari mulut ke mulut.
- Pencari sulit membandingkan harga bulanan (kisaran Rp500.000 – Rp3.000.000), tipe kos (Putra/Putri/Campur), fasilitas, dan status ketersediaan kamar secara cepat.
- Pemilik sulit memperbarui data kos dan jumlah kamar tersedia secara terpusat agar selalu akurat bagi pencari.

## Yang Diharapkan Bisa Dilakukan (Versi 1)
1. **Daftar & Detail Kos (Slice 1):** Pencari melihat daftar kos dari backend nyata dan membuka detail tiap kos (nama, area, alamat, harga bulanan berupa angka, tipe kos Putra/Putri/Campur, fasilitas [WiFi, AC, KM Dalam, Parkir, Dapur], deskripsi, dan jumlah kamar tersedia).
2. **Pencarian & Filter (Slice 2):** Pencari mencari berdasarkan area/nama (tidak peka huruf besar-kecil) serta menyaring berdasarkan harga maksimal, tipe kos, dan fasilitas.
3. **Autentikasi Pemilik (Slice 3):** Pemilik dapat mendaftar, masuk, dan keluar menggunakan Email & Password (Supabase Auth). Pencari tetap dapat memakai fitur pencarian tanpa login.
4. **Kelola Kos Milik Sendiri (Slice 4):** Pemilik yang sudah login dapat menambah kos baru, mengubah, dan menghapus **hanya kos miliknya sendiri** (tidak bisa mengubah/menghapus kos milik pemilik lain).
5. **Ketersediaan Kamar (Slice 5 — Bonus):** Pemilik dapat memperbarui jumlah kamar tersedia; perubahan langsung tampil di sisi pencari, dan jika jumlah kamar 0 ditampilkan status **"Penuh"**.

## Batasan
- Aplikasi mobile dibuat dengan **Flutter** (diuji di Chrome/Windows selama pengembangan dan dirilis dalam bentuk **APK Android** melalui GitHub Releases).
- Backend menggunakan **Supabase** (PostgreSQL, Auth, Row Level Security).
- **Yang TIDAK masuk versi 1:** pembayaran online, chat, kontak telepon/WA, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, serta peta/lokasi GPS.
- **Keamanan:** tidak ada API key, password, atau data pribadi di dalam dokumen, kode, maupun repository.
