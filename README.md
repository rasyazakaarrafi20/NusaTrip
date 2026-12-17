# NusaTrip

Aplikasi Android Eksplorasi dan Perencanaan Perjalanan Wisata Indonesia Berbasis Flutter

NusaTrip merupakan aplikasi berbasis Flutter yang dirancang untuk membantu pengguna menjelajahi destinasi wisata Indonesia, mencari destinasi berdasarkan kategori, melihat detail informasi wisata, menyimpan destinasi favorit, mengelola riwayat/rencana perjalanan, serta mengelola profil pengguna.

Aplikasi ini awalnya dikembangkan sebagai aplikasi web berbasis Flutter dan kemudian dikembangkan ke platform Android dengan integrasi API, autentikasi, database cloud, serta berbagai package pendukung.

---

## Fitur Utama

- Autentikasi Pengguna (Login & Register): Menggunakan Supabase Auth dengan validasi input, indikator loading, dan penanganan error via SnackBar.
- Beranda & Banner Destinasi: Menampilkan destinasi pilihan melalui widget ExploreBanner yang interaktif (dapat diklik dan difavoritkan).
- Pencarian & Filter Destinasi: Filter multi-kriteria berdasarkan nama, lokasi, provinsi, pulau, dan kategori.
- GridView Responsif: Menampilkan kartu destinasi (DestinationCard) dengan jumlah kolom adaptif (2 kolom di HP, 3-4 kolom di layar lebar).
- Halaman Detail Wisata: Menampilkan informasi lengkap destinasi, galeri foto, dan navigasi kembali dengan pembaruan state otomatis.
- Favorit & Riwayat Perjalanan: Menyimpan destinasi favorit serta menampilkan halaman Riwayat pada navigasi utama (BottomNav).
- Manajemen Profil:
  - Ganti foto profil dari galeri menggunakan image_picker dan unggah ke Supabase Storage (avatars).
  - Pembuatan avatar kartun kustom menggunakan Fluttermoji.
- Halaman About Us: Menampilkan profil anggota kelompok pengembang aplikasi.

---

## Teknologi & Package yang Digunakan

- Framework: Flutter & Dart
- Backend & Auth: Supabase (Supabase Auth, Storage, Metadata)
- HTTP Client / API: Dio (ApiClient, WisataService)
- Pemilih Gambar: image_picker
- Avatar Kustom: Fluttermoji
- Flutter Gems: Supabase, Banner Homepage (ExploreBanner), dan komponen profil.

---

## Tim Penyusun (Kelompok 3)

Program Studi S1 Teknik Informatika - Universitas Negeri Surabaya (UNESA)

| No | Nama | NIM |
|----|------|-----|
| 1 | Dea Apriani Agustin | 25051204387 |
| 2 | Fauzan Ramdhani Fajri | 25051204400 |
| 3 | Aghnia Khairi Faza Maverika | 25051204404 |
| 4 | Nila Nazatul Fafa | 25051204415 |
| 5 | Rasya Zaka Arrafi | 25051204419 |

---

## Lisensi
Proyek ini dibuat untuk keperluan Praktikum Pemrograman Berbasis Platform (PBP), Program Studi S1 Teknik Informatika, Universitas Negeri Surabaya.