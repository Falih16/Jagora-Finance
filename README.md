# Jagora Finance (Versi Flat — Siap Upload GitHub & GitHub Pages)

Folder ini sengaja disusun **tanpa subfolder** agar seluruh file bisa langsung di-drag & drop ke GitHub Web UI dan langsung berjalan di **GitHub Pages** tanpa `npm install` atau proses build.

## Daftar File (Semua di Root)
- `index.html` — Halaman utama aplikasi
- `app.js` — Aplikasi lengkap (Double-Entry Ledger Engine + UI React)
- `styles.css` — Stylesheet Tailwind CSS terkompilasi + DM Sans
- `jagora-logo.png` — Logo Jagora Technologies transparan
- `jagora-demo-backup.json` — File data demo, siap dimuat lewat **Kelola data → Pulihkan dari cadangan**
- `README.md` — Panduan penggunaan & deploy
- `supabase-setup.sql` — Skrip database untuk login & penyimpanan cloud (opsional)

## Cara Upload ke GitHub (Tanpa Subfolder)
1. Buat repository baru di GitHub (misalnya `jagora-finance`).
2. Klik **uploading an existing file** atau **Add file → Upload files**.
3. Buka folder `jagora-finance-github`, pilih **semua file sekaligus** (`Ctrl+A`), lalu drag & drop ke GitHub.
4. Klik **Commit changes**.

## Cara Mengaktifkan Online Gratis (GitHub Pages)
1. Buka tab **Settings → Pages** di repository GitHub Anda.
2. Pada **Build and deployment → Source**, pilih **Deploy from a branch**.
3. Pilih branch **`main`** dan folder **`/ (root)`**, lalu klik **Save**.
4. Tunggu ±1 menit, aplikasi langsung online dan siap digunakan!

## Penyimpanan Data
- Di GitHub Pages (static hosting), semua data otomatis tersimpan di `localStorage` browser Anda setiap ada perubahan. Statusnya terlihat di kanan atas (di ponsel: di menu samping). `Ctrl+S` menyimpan saat itu juga, dan tombol **Coba simpan lagi** muncul jika penyimpanan gagal.
- Tombol **Kelola data** di bagian bawah sidebar berisi tiga hal:
  - **Unduh cadangan**: menyimpan seluruh data ke satu file `.json`, misalnya untuk dipindahkan ke perangkat lain.
  - **Pulihkan dari cadangan**: menampilkan isi file dulu, lalu mengganti data setelah Anda setuju (bisa dicoba dengan `jagora-demo-backup.json`).
  - **Kosongkan data**: menghapus semua data setelah Anda mengetik KOSONGKAN.
- Sebelum data diganti atau dikosongkan, cadangan data saat itu diunduh otomatis.

## Login & Penyimpanan Cloud (Supabase, opsional)
Tanpa pengaturan ini aplikasi berjalan seperti biasa: tanpa login, data hanya di browser. Setelah diaktifkan, aplikasi meminta login dan data tersimpan di Supabase sehingga bisa dibuka dari perangkat mana pun.

1. Buat project di [supabase.com](https://supabase.com).
2. Buka **SQL Editor → New query**, tempel seluruh isi `supabase-setup.sql`, lalu **Run**.
3. Buka **Authentication → Sign In / Providers**:
   - Pastikan **Email** aktif.
   - Matikan **Allow new users to sign up**, supaya hanya akun undangan yang bisa masuk.
4. Buka **Authentication → URL Configuration**. Isi **Site URL** dan **Redirect URLs** dengan alamat GitHub Pages Anda, misalnya `https://namaanda.github.io/jagora-finance/`.
5. Buka **Project Settings → API**. Salin **Project URL** dan **anon public key** ke `index.html`:
   ```js
   window.__JAGORA_SUPABASE__ = { url: "https://xxxx.supabase.co", anonKey: "eyJ..." };
   ```
   Anon key memang aman berada di frontend karena data dilindungi Row Level Security. **Jangan** menaruh `service_role` key.
6. Undang pengguna lewat **Authentication → Users → Invite user**:
   - Pengguna menerima email, membuka link, lalu membuat password di aplikasi.
   - Pengguna pertama otomatis menjadi `owner`, pengguna berikutnya `member`.

Catatan:
- Saat login pertama kali, jika data cloud masih kosong dan browser punya data lama, aplikasi menawarkan untuk mengunggahnya.
- Setiap simpan memakai nomor revisi. Jika data sudah diubah dari perangkat lain, aplikasi menolak menimpa dan meminta Anda memuat ulang halaman.
- Tombol **Keluar** ada di bagian bawah sidebar. Saat keluar, salinan data di browser dihapus.
