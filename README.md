# GiziKu Campus — GitHub Pages + Supabase Auth

Versi ini mengganti login lokal/demo dengan autentikasi email-password Supabase. Role `admin` tidak dapat dipilih saat pendaftaran; akun baru selalu dibuat sebagai `mahasiswa`. Administrator pertama dipromosikan langsung melalui SQL Editor Supabase.

## Isi paket

- `index.html` — aplikasi GiziKu.
- `config.js` — URL Project Supabase dan anon/publishable key.
- `supabase_schema.sql` — tabel profil, trigger pembuatan profil, dan Row Level Security (RLS).
- `.github/workflows/deploy.yml` — otomatis menerbitkan situs ke GitHub Pages setiap ada push ke `main`.

## A. Siapkan Supabase

1. Buat project di [Supabase](https://supabase.com/dashboard).
2. Buka **Project Settings → API** (atau halaman API Keys pada dashboard terbaru).
3. Salin **Project URL** dan **anon/public key** atau **publishable key**. Jangan gunakan `service_role` atau secret key di browser.
4. Edit `config.js`, lalu ganti dua nilai placeholder:
   - `ISI_URL_PROJECT_SUPABASE`
   - `ISI_ANON_ATAU_PUBLISHABLE_KEY_SUPABASE`
5. Buka **SQL Editor → New query**, tempel semua isi `supabase_schema.sql`, lalu tekan **Run**.
6. Di **Authentication → URL Configuration**, tambahkan URL GitHub Pages setelah situs diterbitkan ke daftar **Redirect URLs**. Contoh: `https://USERNAME.github.io/NAMA-REPOSITORY/`.
7. Pastikan penyedia **Email** aktif pada Authentication. Bila konfirmasi email diaktifkan, mahasiswa harus memverifikasi email sebelum login.

## B. Buat akses ADMIN Anda

1. Jalankan situs atau buka halaman GitHub Pages setelah diterbitkan.
2. Pada layar login, pilih **Daftar mahasiswa** dan buat akun dengan email milik Anda sendiri. Gunakan password unik minimal 8 karakter.
3. Verifikasi email dari Supabase (bila diminta), lalu login sekali agar profil akun tercipta.
4. Di Supabase Dashboard → **SQL Editor**, jalankan SQL ini dengan mengganti alamat email contoh menjadi email Anda:

```sql
update public.profiles
set role = 'admin'
where id = (
  select id from auth.users
  where lower(email) = lower('EMAIL_ADMIN_ANDA')
);
```

5. Logout dari GiziKu lalu login kembali. Bagian atas aplikasi akan menunjukkan `ADMIN · Nama Anda`.

Jangan memasukkan password/email rahasia ke file GitHub. Jangan pernah memasukkan Supabase `service_role` key atau secret key ke `config.js`.

## C. Terbitkan ke GitHub Pages

1. Buat repository GitHub baru, misalnya `giziku-campus`.
2. Upload semua isi folder paket ini ke root repository, termasuk folder `.github/workflows/`.
3. Commit ke branch `main`.
4. Buka **Settings → Pages** pada repository. Pada **Build and deployment → Source**, pilih **GitHub Actions**.
5. Buka tab **Actions** dan tunggu workflow `Deploy GiziKu Campus to GitHub Pages` selesai dengan status berhasil.
6. Alamat situs akan terlihat di **Settings → Pages**. Tambahkan alamat itu ke Redirect URLs Supabase.

## Catatan keamanan dan batasan

- GitHub Pages adalah hosting statis. File situs bersifat publik; jangan menyimpan password atau secret backend di dalamnya.
- Supabase Auth memvalidasi akun di server; RLS membatasi pembacaan profil hanya ke akun yang sedang login. Role admin hanya dapat diubah melalui dashboard/database, bukan form pendaftaran.
- Fitur materi dan kalkulator berjalan di browser. Catatan, menu, NCP, hasil kuis, serta rekaman praktikum masih disimpan lokal pada browser/perangkat masing-masing dan belum tersinkron ke server.
- Role admin pada versi ini berfungsi sebagai identitas/peran admin yang ditampilkan pada aplikasi; panel administrasi untuk mengelola daftar akun atau konten belum dibuat.
- Untuk aplikasi kampus dengan data mahasiswa terpusat, perlu tabel server tambahan dengan kebijakan RLS per pengguna dan pengujian akses.
