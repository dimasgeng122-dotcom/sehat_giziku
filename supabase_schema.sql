-- GiziKu Campus: profil, role dan kawalan akses akaun
-- Jalankan sekali pada Supabase Dashboard > SQL Editor > New query.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'Mahasiswa Gizi',
  role text not null default 'mahasiswa' check (role in ('mahasiswa', 'admin')),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Akses API hanya boleh membaca profil sendiri.
revoke all on table public.profiles from anon, authenticated;
grant select on table public.profiles to authenticated;

drop policy if exists "Read own profile" on public.profiles;
create policy "Read own profile"
  on public.profiles
  for select
  to authenticated
  using ((select auth.uid()) = id);

-- Profil dibuat otomatis untuk akun baru. Role default selalu mahasiswa.
create or replace function public.giziku_handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data ->> 'full_name', ''), 'Mahasiswa Gizi'),
    'mahasiswa'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function public.giziku_handle_new_user() from public, anon, authenticated;

drop trigger if exists giziku_on_auth_user_created on auth.users;
create trigger giziku_on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.giziku_handle_new_user();

-- PENTING: setelah akun Anda dibuat lewat form Daftar Mahasiswa dan email diverifikasi,
-- ganti EMAIL_ADMIN_ANDA dengan email akun Anda, lalu jalankan perintah ini secara terpisah:
-- update public.profiles
-- set role = 'admin'
-- where id = (select id from auth.users where lower(email) = lower('EMAIL_ADMIN_ANDA'));
--
-- Jalankan promosi admin hanya melalui SQL Editor Supabase (bukan dari browser).
-- Semua akun baru selain yang dipromosikan tetap ber-role mahasiswa.
