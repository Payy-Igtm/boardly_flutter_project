# 📋 Boardly Flutter Project

Aplikasi Project Management & Kolaboratif modern yang fully responsive dengan **Clean Architecture**. Proyek ini menggunakan **Flutter SDK**, manajemen state **Riverpod (Notifier)**, dan terhubung sinkron ke database **Cloud Firestore & Firebase Auth**.

## 🚀 Panduan Menjalankan Proyek di VS Code (100% Berhasil)

Ikuti langkah-langkah mudah berikut untuk membuka dan menjalankan proyek ini di berbagai platform pilihan Anda:

### 1. Buka Proyek di VS Code
- Ekstrak berkas `boardly_flutter_project.zip` ke dalam folder komputer Anda.
- Buka software **Visual Studio Code (VS Code)**.
- Klik **File** -> **Open Folder...** -> pilih folder hasil ekstrak tersebut.
- Pastikan ekstensi **Dart** dan **Flutter** sudah terinstal di VS Code Anda.

### 2. Buat Native Platform (Android, iOS, Web Chrome, macOS, Windows)
Agar proyek terbuat dengan sistem native yang segar dan 100% cocok dengan versi SDK lokal komputer Anda, jalankan perintah rahasia berikut di **Terminal VS Code** Anda:
```bash
flutter create --platforms=android,ios,web,macos,windows .
```
*Perintah di atas akan otomatis melahirkan folder native `android/`, `ios/`, `web/`, `macos/`, dan `windows/` yang higienis dan terlepas dari segala error cache sebelumnya.*

### 3. Sinkronisasi Library Dependensi
Jalankan perintah ini di Terminal untuk menyambungkan semua paket yang terdaftar di pubspec.yaml:
```bash
flutter pub get
```

### 4. Setup Koneksi Database Firebase Anda (100% Hubungan Akun)
Untuk menghubungkan aplikasi ini ke Database Firebase asli Anda secara mandiri di semua platform sekaligus, Anda dapat melakukan salah satu dari 2 cara berikut:

#### Cara Praktis (Sangat Direkomendasikan):
1. Install Firebase CLI di komputer Anda jika belum.
2. Jalankan perintah berikut di Terminal folder proyek:
   ```bash
   flutterfire configure
   ```
3. Ikuti instruksi di layar komputer. Firebase CLI akan otomatis membuatkan berkas `lib/firebase_options.dart` yang telah terikat 100% dengan akun proyek Firebase Anda untuk seluruh target platform (Web/Chrome, Android, iOS, macOS, Windows).

#### Cara Manual:
1. Masuk ke [Firebase Console](https://console.firebase.google.com).
2. Daftarkan aplikasi Anda dan unduh/salin kredensial kunci aplikasi:
   - **Web/Chrome**: Salin nilai objek konfigurasi Firebase Web ke dalam variabel `web` di `lib/firebase_options.dart`.
   - **Android**: Unduh berkas `google-services.json` ke folder `android/app/`.
   - **iOS**: Unduh berkas `GoogleService-Info.plist` ke folder `ios/Runner/`.

### 5. Jalankan Aplikasi di Google Chrome (Web) atau Platform Lainnya
- Di pojok kanan bawah jendela VS Code Anda, klik **Target Device** (pilihan perangkat Anda).
- Pilih perangkat tujuan seperti:
  - **Chrome (web-javascript)** untuk membuka di Google Chrome.
  - **Android Emulator / Real Device** untuk perangkat seluler Android.
  - **iOS Simulator** (khusus macOS) untuk mengetes iPhone.
  - **Windows (desktop)** atau **macOS (desktop)** untuk mode aplikasi desktop.
- Tekan tombol **F5** pada keyboard Anda atau klik tab **Run & Debug -> Start Debugging** untuk meluncurkan dengan performa tinggi!
- Alternatifnya, jalankan lewat Terminal dengan perintah:
  ```bash
  flutter run -d chrome
  ```

## 📂 Struktur Folder Proyek
- `lib/core/theme/` : Menampung warna, font, dan visual UI terpusat.
- `lib/models/` : Struktur model data aman dari database Firestore (User, Project, Task).
- `lib/services/` : Akses API dan sinkronisasi data Firebase Firestore & Authentication.
- `lib/providers/` : State-management modern Riverpod asinkron.
- `lib/views/` : Kumpulan layar menu antarmuka (Login, Dashboard, Board Project, forms, profile, dll).
