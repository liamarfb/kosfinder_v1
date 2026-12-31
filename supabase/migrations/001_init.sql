-- Migration 001: Tabel kos dan Row Level Security (RLS) untuk KosFinder v1

create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  nama text not null check (char_length(trim(nama)) > 0),
  area text not null check (char_length(trim(area)) > 0),
  alamat text not null check (char_length(trim(alamat)) > 0),
  harga integer not null check (harga >= 100000),
  tipe_kos text not null check (tipe_kos in ('Putra', 'Putri', 'Campur')),
  fasilitas text[] not null default '{}',
  deskripsi text not null default '',
  kamar_tersedia integer not null default 1 check (kamar_tersedia >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indeks untuk mempercepat urutan terbaru dan filter pemilik
create index if not exists idx_kos_created_at on public.kos (created_at desc);
create index if not exists idx_kos_owner_id on public.kos (owner_id);

-- Aktifkan Row Level Security (wajib agar policy ditegakkan di backend)
alter table public.kos enable row level security;

-- Policy 1: Semua pengguna (pencari tanpa login maupun pemilik) boleh melihat daftar & detail kos
create policy "kos_select_public"
  on public.kos
  for select
  to anon, authenticated
  using (true);

-- Policy 2: Hanya pemilik yang sudah login boleh menambah kos, dan owner_id harus miliknya sendiri
create policy "kos_insert_own"
  on public.kos
  for insert
  to authenticated
  with check (auth.uid() = owner_id);

-- Policy 3: Hanya pemilik asli yang boleh mengubah kos miliknya (dan tidak boleh memindahkan owner_id ke orang lain)
create policy "kos_update_own"
  on public.kos
  for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- Policy 4: Hanya pemilik asli yang boleh menghapus kos miliknya
create policy "kos_delete_own"
  on public.kos
  for delete
  to authenticated
  using (auth.uid() = owner_id);
