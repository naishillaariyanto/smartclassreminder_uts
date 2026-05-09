# Product Requirements Document

## Smart Class Reminder

### 1. Ringkasan Produk

Smart Class Reminder adalah aplikasi Android berbasis Flutter untuk membantu mahasiswa menyimpan, melihat, dan mengelola jadwal kuliah secara lokal di perangkat. Aplikasi dirancang ringan, modern, stabil untuk release Android, dan tidak bergantung pada Firebase atau layanan backend.

### 2. Tujuan

- Membantu mahasiswa mencatat jadwal kuliah dengan cepat.
- Menyediakan tampilan dashboard yang ringkas dan mudah dipahami.
- Menyimpan data nama mahasiswa dan jadwal secara lokal menggunakan SharedPreferences.
- Memberikan pengingat sederhana berdasarkan pilihan menit sebelum jadwal, selama aplikasi sedang terbuka.
- Menjaga aplikasi tetap ringan dengan dependency minimal.

### 3. Target Pengguna

- Mahasiswa yang ingin mencatat jadwal kuliah harian.
- Pengguna Android yang membutuhkan aplikasi jadwal sederhana tanpa login akun online.
- Pengguna yang mengutamakan aplikasi ringan dan mudah digunakan.

### 4. Platform

- Android
- Dibangun menggunakan Flutter stable dengan null safety.

### 5. Ruang Lingkup Fitur

#### 5.1 Splash Screen

- Menampilkan nama aplikasi Smart Class Reminder.
- Menampilkan icon aplikasi.
- Icon memiliki animasi gerak halus agar tampilan lebih hidup.
- Setelah beberapa saat, aplikasi mengecek data nama mahasiswa.
- Jika nama sudah tersimpan, pengguna masuk ke Home Page.
- Jika belum ada nama tersimpan, pengguna masuk ke Login Page.

#### 5.2 Login Page

- Pengguna mengisi nama mahasiswa.
- Nama tidak boleh kosong.
- Tombol `LANJUT` menyimpan nama ke SharedPreferences.
- Setelah login berhasil, pengguna diarahkan ke Home Page.
- Tampilan dibuat clean dengan card, icon aplikasi, dan informasi bahwa data tersimpan lokal.

#### 5.3 Home Page / Dashboard

- Menampilkan greeting: `Halo, [nama]`.
- Menampilkan total jadwal tersimpan.
- Menampilkan komponen dashboard:
  - Jumlah jadwal hari ini.
  - Jumlah pengingat aktif.
  - Jadwal terdekat.
- Menampilkan list jadwal kuliah.
- Menyediakan Floating Action Button untuk tambah jadwal.
- Menyediakan Drawer sederhana:
  - Nama mahasiswa.
  - Beranda.
  - Logout.
- Logout menghapus nama mahasiswa dari SharedPreferences dan mengembalikan pengguna ke Login Page.

#### 5.4 Jadwal Kuliah

Setiap jadwal memiliki data:

- Mata kuliah.
- Hari.
- Tanggal, bulan, dan tahun.
- Jam kuliah.
- Ruangan.
- Dosen.
- Status pengingat.
- Pilihan menit sebelum jadwal untuk pengingat.

Fitur jadwal:

- Tambah jadwal.
- Edit jadwal.
- Hapus jadwal.
- Detail jadwal.

#### 5.5 Tambah dan Edit Jadwal

- Form berisi field mata kuliah, hari, tanggal, jam, ruangan, dosen, dan pengingat.
- Tanggal dipilih menggunakan date picker.
- Jam dipilih menggunakan time picker format 24 jam.
- Pengingat alarm berupa pilihan:
  - Saat jadwal mulai.
  - 5 menit sebelum jadwal.
  - 10 menit sebelum jadwal.
  - 15 menit sebelum jadwal.
  - 30 menit sebelum jadwal.
  - 45 menit sebelum jadwal.
  - 60 menit sebelum jadwal.
- Semua field utama wajib diisi.
- Data disimpan lokal setelah pengguna menekan tombol simpan.

#### 5.6 Detail Jadwal

- Menampilkan detail lengkap jadwal.
- Menampilkan status pengingat.
- Menyediakan tombol edit jadwal.
- Menyediakan tombol hapus jadwal.

#### 5.7 Pengingat

- Pengingat dihitung berdasarkan jam kuliah dikurangi pilihan menit sebelum jadwal.
- Jika jadwal cocok dengan waktu sekarang, aplikasi menampilkan dialog pengingat.
- Pengingat bekerja selama aplikasi sedang terbuka.
- Aplikasi tidak menggunakan plugin notifikasi, alarm, atau background service agar tetap ringan dan sesuai batasan release.

### 6. Penyimpanan Data

Data disimpan menggunakan SharedPreferences.

Data yang disimpan:

- Nama mahasiswa.
- Daftar jadwal kuliah dalam bentuk JSON string.

Tidak ada penyimpanan cloud, Firebase, database server, atau autentikasi online.

### 7. Desain UI

- Menggunakan Material Design 3.
- Warna utama biru dan ungu.
- Menggunakan card rounded modern.
- Layout responsif untuk berbagai ukuran layar Android.
- Background menggunakan animasi gradient/glow ringan.
- Tidak menggunakan plugin UI berat.
- Splash dan Login menggunakan icon aplikasi yang konsisten.

### 8. Batasan Teknis

- Tidak menggunakan Firebase.
- Tidak menggunakan plugin notifikasi.
- Tidak menggunakan plugin alarm.
- Tidak menggunakan plugin berat yang berisiko crash pada APK release.
- Menggunakan Navigator biasa.
- Menggunakan SharedPreferences sebagai dependency utama.
- Menggunakan null safety.
- Menghindari API deprecated sebisa mungkin, dengan pengecualian `withOpacity()` karena mengikuti spesifikasi project.
- Minify dan shrinkResources disabled pada release build Android.

### 9. Dependency

Dependency utama:

```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.2.2
```

### 10. Struktur Project

```text
lib/
  main.dart
  models/
    jadwal.dart
  pages/
    splash_page.dart
    login_page.dart
    home_page.dart
    tambah_jadwal_page.dart
    detail_jadwal_page.dart
  services/
    storage_service.dart
assets/
  images/
    app_icon.png
```

### 11. Acceptance Criteria

- Aplikasi dapat dibuka dari Splash Screen.
- Pengguna baru diarahkan ke Login Page.
- Login gagal jika nama kosong.
- Login berhasil menyimpan nama dan masuk ke Home Page.
- Home Page menampilkan greeting dengan nama mahasiswa.
- Pengguna dapat menambahkan jadwal baru.
- Pengguna dapat memilih tanggal menggunakan date picker.
- Pengguna dapat memilih jam menggunakan time picker.
- Pengguna dapat mengaktifkan pengingat dan memilih menit sebelum jadwal.
- Jadwal tersimpan tetap muncul setelah aplikasi dibuka ulang.
- Pengguna dapat melihat detail jadwal.
- Pengguna dapat mengedit jadwal.
- Pengguna dapat menghapus jadwal.
- Drawer menampilkan nama mahasiswa, menu Beranda, dan Logout.
- Logout menghapus sesi nama mahasiswa.
- `flutter analyze` tidak menghasilkan issue.
- `flutter test` lulus.

### 12. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
| --- | --- | --- |
| Pengingat tidak muncul saat aplikasi tertutup | Pengguna tidak menerima alarm background | Jelaskan batasan fitur dan hindari plugin alarm/notifikasi sesuai spesifikasi |
| Data SharedPreferences terhapus jika app data dibersihkan | Jadwal hilang | Data disimpan lokal dan tidak bergantung cloud |
| Format data lama berubah | Jadwal lama berpotensi tidak terbaca | Model dibuat toleran terhadap field lama dan nilai kosong |
| Layar kecil penuh oleh form | UI sulit digunakan | Form menggunakan ListView dan layout responsif |

### 13. Out of Scope

- Login dengan akun online.
- Firebase Authentication.
- Cloud sync.
- Push notification.
- Alarm background saat aplikasi tertutup.
- Kalender eksternal.
- Export/import jadwal.
- Multi-user dalam satu perangkat.

### 14. Rencana Pengembangan Lanjutan

- Menambahkan pencarian jadwal.
- Menambahkan filter berdasarkan hari.
- Menambahkan mode tema gelap.
- Menambahkan backup lokal ke file.
- Menambahkan notifikasi background jika batasan plugin diizinkan pada versi berikutnya.
