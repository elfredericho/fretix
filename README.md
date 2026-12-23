# FRETIX

FRETIX merupakan aplikasi pemesanan tiket bioskop berbasis web yang dibuat menggunakan Flutter dan Supabase. Aplikasi ini memungkinkan pelanggan melihat film, memilih jadwal tayang, menentukan kursi, melakukan pembayaran, hingga mendapatkan e-tiket.

Selain halaman pelanggan, FRETIX juga menyediakan halaman admin untuk mengelola film, jadwal, pesanan, dan validasi tiket.

**Demo:** https://fretix-cinema.vercel.app

> **Catatan:** Pembayaran masih berupa simulasi dan belum terhubung dengan payment gateway.

## Fitur

### Pelanggan
- Melihat daftar film yang sedang dan segera tayang.
- Melihat detail dan informasi film.
- Memilih tanggal dan jadwal tayang.
- Memilih kursi sesuai ketersediaan.
- Mengisi data pemesan dan melakukan checkout.
- Pembayaran melalui simulasi QRIS dan transfer bank.
- Mendapatkan e-tiket berupa kode booking dan QR Code.
- Melihat kembali tiket melalui fitur cek tiket.

### Admin
- Dashboard ringkasan penjualan dan aktivitas bioskop.
- Menambah, mengubah, dan menghapus data film.
- Mengatur jadwal tayang dan harga tiket.
- Melihat dan mengelola pesanan pelanggan.
- Melakukan validasi tiket melalui pemindaian QR Code atau kode booking.

## Teknologi

Teknologi dan tools yang digunakan dalam project ini:

- **Flutter & Dart** — Pengembangan aplikasi.
- **Supabase** — Backend, autentikasi, dan database PostgreSQL.
- **GetX** — State management.
- **go_router** — Navigasi halaman.
- **Forui & Material** — Komponen UI.
- **Lucide Icons** — Ikon aplikasi.
- **qr_flutter** — Pembuatan QR Code.
- **mobile_scanner** — Pemindaian QR Code.
- **Vercel** — Hosting aplikasi.

## Tampilan

Aplikasi menggunakan desain dengab warna utama biru kobalt (`#1D3FBB`) dan aksen kuning (`#FFC400`).

## Akun Demo

Akses halaman admin melalui `/admin`.

- **Email:** `fretixcinema@gmail.com`
- **Password:** `fretix123`

## Catatan

Beberapa fitur masih dapat dikembangkan lebih lanjut, di antaranya:
- Integrasi payment gateway.
- Notifikasi tiket melalui WhatsApp atau email.
- Sistem pembatalan dan pengembalian dana.
- Pembagian hak akses admin berdasarkan peran.

## Pembuat

**Sultan Frederick P. S.**
**202343501725**

Universitas Indraprasta PGRI (UNINDRA)  
Teknik Informatika

GitHub: [@elfredericho](https://github.com/elfredericho)
