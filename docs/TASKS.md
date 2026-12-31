# TASKS — KosFinder (Versi 1.0)

Disusun per *vertical slice* dari `docs/PRD.md` dan `docs/ARCHITECTURE.md`. Setiap slice menghasilkan aplikasi yang bisa dijalankan.

## Slice 1 — Daftar & Detail Kos (Wajib)
| ID | Tujuan | Story & AC | File Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T01 | Pasang package `provider` & `supabase_flutter`, konfigurasi `--dart-define`, dan panduan di README | US01, NFR Keamanan | `pubspec.yaml`, `lib/config/supabase_config.dart`, `README.md`, `test/supabase_config_test.dart` | `flutter analyze`, `flutter test`, cek README tanpa key asli | DONE |
| T02 | Buat model `Kos` (`fromJson`/`toInsertMap`/`toUpdateMap`) & helper `formatRupiah` | US01-AC1 | `lib/models/kos.dart`, `lib/utils/format_rupiah.dart`, `test/kos_model_test.dart` | `flutter test test/kos_model_test.dart` | DONE |
| T03 | Buat `KosRepository` (abstrak + Supabase) & `KosProvider` (loading, success, empty, error) | US01-AC1, US01-AC2, US01-AC3 | `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/kos_provider_test.dart` | `flutter test test/kos_provider_test.dart` (data, kosong, error) | DONE |
| T04 | Buat `KosListScreen`, `KosDetailScreen`, `AboutScreen` (`2415051087 - Liam Arta Febrio`), & hubungkan `main.dart` | US01-AC1, US01-AC2, US01-AC3 | `lib/main.dart`, `lib/screens/kos_list_screen.dart`, `lib/screens/kos_detail_screen.dart`, `lib/screens/about_screen.dart`, `lib/widgets/kos_card.dart`, `test/widget_test.dart` | Jalankan app: daftar tampil, detail terbuka, matikan internet muncul pesan + Coba Lagi, About tampil NIM-Nama | DONE |

## Slice 2 — Pencarian & Filter (Wajib)
| ID | Tujuan | Story & AC | File Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T05 | Buat fungsi murni `filterKos` (cari area/nama case-insensitive, harga maks, tipe kos, fasilitas AND) | US02-AC1, US02-AC2, US03-AC1, US03-AC2 | `lib/utils/kos_filter.dart`, `test/kos_filter_test.dart` | `flutter test test/kos_filter_test.dart` | DONE |
| T06 | Integrasikan search bar, filter sheet (harga/tipe/fasilitas), & pesan hasil kosong pada `KosProvider` dan `KosListScreen` | US02-AC1, US02-AC2, US03-AC1, US03-AC2 | `lib/providers/kos_provider.dart`, `lib/screens/kos_list_screen.dart`, `lib/widgets/kos_filter_sheet.dart`, `test/kos_provider_test.dart` | Cari "singaraja"/"Singaraja" hasil sama; filter maks Rp2jt & WiFi+AC; uji hasil kosong | DONE |

## Slice 3 — Login Pemilik (Wajib)
| ID | Tujuan | Story & AC | File Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T07 | Buat `AuthRepository` (abstrak + Supabase Auth) & `AuthProvider` (register, login, logout, validasi input) | US04-AC1, US04-AC2 | `lib/repositories/auth_repository.dart`, `lib/providers/auth_provider.dart`, `test/auth_provider_test.dart` | `flutter test test/auth_provider_test.dart` | DONE |
| T08 | Buat `AuthScreen` (Masuk/Daftar) & integrasi tombol akun di AppBar `KosListScreen` | US04-AC1, US04-AC2 | `lib/main.dart`, `lib/screens/auth_screen.dart`, `lib/screens/kos_list_screen.dart` | Register, login, logout di app; uji input salah; pencari tanpa login tetap bisa lihat daftar | DONE |

## Slice 4 — Tambah, Ubah, Hapus Kos Milik Sendiri (Wajib)
| ID | Tujuan | Story & AC | File Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T09 | Tambah validasi form kos & operasi CRUD (`createKos`, `updateKos`, `deleteKos`) di `KosRepository` dan `KosProvider` | US05-AC1, US05-AC2, US06-AC1, US06-AC2, US06-AC3 | `lib/utils/kos_validator.dart`, `lib/repositories/kos_repository.dart`, `lib/providers/kos_provider.dart`, `test/kos_crud_test.dart` | `flutter test test/kos_crud_test.dart` (validasi, CRUD, error RLS ditolak) | DONE |
| T10 | Buat `MyKosScreen` (kos milik sendiri + konfirmasi hapus) & `KosFormScreen` (tambah/ubah kos) | US05-AC1, US05-AC2, US06-AC1, US06-AC2, US06-AC3 | `lib/screens/my_kos_screen.dart`, `lib/screens/kos_form_screen.dart`, `lib/screens/kos_list_screen.dart` | Pemilik A tambah/ubah/hapus kosnya; login Pemilik B: kos Pemilik A tidak bisa diubah/dihapus | TODO |

## Slice 5 — Ketersediaan Kamar (Bonus)
| ID | Tujuan | Story & AC | File Boleh Diubah | Cara Menguji | Status |
|---|---|---|---|---|---|
| T11 | Tambah aksi cepat ubah `kamar_tersedia` (`>= 0`) di `MyKosScreen`/`KosFormScreen` & badge `"Penuh"` saat kamar `0` di daftar dan detail | US07-AC1, US07-AC2 | `lib/providers/kos_provider.dart`, `lib/screens/my_kos_screen.dart`, `lib/widgets/kos_card.dart`, `lib/screens/kos_detail_screen.dart`, `test/kamar_availability_test.dart` | `flutter test`; ubah kamar ke `0` -> tampil `"Penuh"` di daftar & detail; uji input `-1` ditolak | TODO |
