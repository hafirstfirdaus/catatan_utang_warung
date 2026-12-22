# BukuWarung — Aplikasi Catatan Utang-Piutang Warung

Aplikasi mobile berbasis **Flutter** untuk membantu pemilik warung dan pelaku UMKM mencatat transaksi utang pelanggan, memantau pembayaran cicilan, mengelola daftar pelanggan, serta mengirimkan pengingat jatuh tempo secara terstruktur.

## Pengguna Sasaran

Pemilik warung kelontong atau pedagang skala kecil yang membutuhkan pencatatan piutang digital yang rapi, cepat diakses baik saat terhubung ke internet maupun dalam kondisi *offline*, serta terintegrasi dengan kontak dan WhatsApp untuk penagihan.

## Fitur Utama

- **Autentikasi & Manajemen Sesi**: Registrasi dan *login* pemilik warung menggunakan Firebase Authentication dengan sesi yang tetap aktif meskipun aplikasi ditutup.
- **Dashboard Ringkasan Piutang**: Menampilkan total piutang aktif, total yang sudah dibayar, indikator status koneksi (*Online*/*Offline*), filter status jatuh tempo (*Semua*, *Lewat Tempo*, *Belum Tempo*), serta tombol uji notifikasi pengingat.
- **Manajemen Pelanggan (CRUD)**: Tambah, ubah, hapus, pencarian nama, filter status utang pelanggan, serta fitur impor nomor langsung dari kontak perangkat.
- **Catatan Utang & Pembayaran Cicilan (CRUD)**: Pencatatan rincian barang belanjaan, nominal utang, tanggal jatuh tempo, dan riwayat pembayaran cicilan bertahap hingga status berubah menjadi **LUNAS**.
- **Dukungan Mode Offline**: Data tersimpan secara *cloud* di Cloud Firestore dan di-*cache* otomatis ke database lokal SQLite sehingga catatan tetap dapat dibuka tanpa koneksi internet.
- **Integrasi Fitur Perangkat**: Notifikasi lokal terjadwal pada hari jatuh tempo dan pengiriman pesan tagihan otomatis melalui WhatsApp.

## Arsitektur & Struktur Kode

Aplikasi ini menerapkan pola **MVC menggunakan GetX** untuk memisahkan lapisan data, logika bisnis, dan antarmuka pengguna secara terstruktur:

```text
lib/
├── app/
│   ├── data/
│   │   ├── models/          # CustomerModel, DebtModel, PaymentModel
│   │   └── services/        # AuthService, FirestoreService, LocalDbService, DeviceService
│   ├── modules/
│   │   ├── auth/            # Splash, Login, Register (Binding, Controller, View)
│   │   ├── customer/        # Daftar, Detail, Form Pelanggan (Binding, Controller, View)
│   │   ├── dashboard/       # Ringkasan Piutang & Jatuh Tempo (Binding, Controller, View)
│   │   └── debt/            # Form Utang & Detail Cicilan (Binding, Controller, View)
│   └── routes/              # Definisi rute (app_routes.dart) & halaman (app_pages.dart)
├── firebase_options.dart
└── main.dart
```

## Teknologi & Paket Pihak Ketiga

- **Framework & Bahasa**: Flutter & Dart
- **State Management & Navigasi**: `get`
- **Backend & Autentikasi**: `firebase_core`, `firebase_auth`, `cloud_firestore`
- **Penyimpanan Lokal & Koneksi**: `sqflite`, `sqflite_common_ffi_web`, `connectivity_plus`
- **Fitur Perangkat**: `flutter_local_notifications`, `timezone`, `flutter_contacts`, `url_launcher`
- **Tipografi & Format**: `google_fonts`, `intl`

## Cara Menjalankan Aplikasi

1. **Prasyarat**
   - Flutter SDK telah terpasang dan dikonfigurasi (`flutter doctor` berjalan tanpa error).
   - Perangkat Android fisik (dengan *USB/Wireless Debugging* aktif) atau Android Emulator.

2. **Clone Repositori**
   ```bash
   git clone [https://github.com/hafirstfirdaus/catatan_utang_warung.git](https://github.com/hafirstfirdaus/catatan_utang_warung.git)
   cd catatan_utang_warung
   ```

3. **Instalasi Dependensi**
   ```bash
   flutter pub get
   ```

4. **Konfigurasi Firebase**
   - Pastikan proyek Firebase telah mengaktifkan layanan **Authentication (Email/Password)** dan **Cloud Firestore**.
   - Pastikan file `android/app/google-services.json` dan `lib/firebase_options.dart` sesuai dengan konfigurasi proyek Firebase yang digunakan.

5. **Menjalankan Aplikasi (Debug)**
   ```bash
   flutter run
   ```

6. **Build APK Rilis**
   ```bash
   flutter build apk --release
   ```
   File APK hasil *build* tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

## Tim Pengembang

**Kelompok 6C — Program Studi Informatika, Universitas Sultan Ageng Tirtayasa**

- **Muhammad Hafirst Firdaus** — NIM `3337240051` (Kelas C)
- **Marco Eka Putra Naibaho** — NIM `3337240067` (Kelas C)
- **Muhammad Fahriz Abiliansyah** — NIM `3337240087` (Kelas C)
