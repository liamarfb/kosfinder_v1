-- Migration 002: Grant hak akses tingkat tabel untuk role anon dan authenticated
-- Diperlukan pada proyek Supabase terbaru di samping Row Level Security (RLS)
-- pada 001_init.sql agar PostgreSQL mengizinkan evaluasi policy RLS.

grant usage on schema public to anon, authenticated;

-- Pencari tanpa login (anon) hanya boleh membaca (SELECT) data kos publik
grant select on table public.kos to anon;

-- Pemilik yang sudah login (authenticated) boleh SELECT/INSERT/UPDATE/DELETE
-- dengan pembatasan baris owner_id = auth.uid() yang tetap ditegakkan oleh RLS
grant select, insert, update, delete on table public.kos to authenticated;
