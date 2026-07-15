// File konfigurasi Firebase otomatis untuk multi-platform
// Abaikan peringatan linter
// ignore_for_file: lines_longer_than_80_chars, avoid_classes_with_only_static_members

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;


/// Default [FirebaseOptions] untuk inisialisasi aplikasi lintas platform Anda.

///
/// Catatan:
/// Pada versi Flutter tertentu, `defaultTargetPlatform` dan `TargetPlatform`
/// bisa tidak tersedia dari import yang berbeda.
/// Untuk menghindari error kompilasi, pemilihan platform dilakukan
/// menggunakan `kIsWeb` saja.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // Untuk Web, gunakan konfigurasi web.
    if (kIsWeb) {
      return web;
    }

    // Untuk non-web, gunakan konfigurasi Android.
    // Untuk Chrome/Web, cabang ini tidak dieksekusi.
    return android;

  }

  // --- 1. CONFIG UNTUK CHROME / WEB BROWSER ---
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBitUsFKin2v0k7HU7eK8swl6mFnbo3t3Y',
    appId: '1:858478674102:web:TODO',
    messagingSenderId: '858478674102',
    projectId: 'boardlyapp-85c68',
    authDomain: 'boardlyapp-85c68.firebaseapp.com',
    storageBucket: 'boardlyapp-85c68.firebasestorage.app',
  );

  // --- 2. CONFIG UNTUK ANDROID ---
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBitUsFKin2v0k7HU7eK8swl6mFnbo3t3Y',
    appId: '1:858478674102:android:5f425b02c0e6e7500d2617',
    messagingSenderId: '858478674102',
    projectId: 'boardlyapp-85c68',
    storageBucket: 'boardlyapp-85c68.firebasestorage.app',
  );

  // --- 3. CONFIG UNTUK IOS (IPHONE/IPAD) ---
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBitUsFKin2v0k7HU7eK8swl6mFnbo3t3Y',
    appId: '1:858478674102:ios:TODO',
    messagingSenderId: '858478674102',
    projectId: 'boardlyapp-85c68',
    storageBucket: 'boardlyapp-85c68.firebasestorage.app',
    iosBundleId: 'com.example.boardlyApp',
  );

  // --- 4. CONFIG UNTUK MAC OS DESKTOP ---
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBitUsFKin2v0k7HU7eK8swl6mFnbo3t3Y',
    appId: '1:858478674102:ios:TODO',
    messagingSenderId: '858478674102',
    projectId: 'boardlyapp-85c68',
    storageBucket: 'boardlyapp-85c68.firebasestorage.app',
    iosBundleId: 'com.example.boardlyApp',
  );

  // --- 5. CONFIG UNTUK WINDOWS DESKTOP ---
  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBitUsFKin2v0k7HU7eK8swl6mFnbo3t3Y',
    appId: '1:858478674102:windows:TODO',
    messagingSenderId: '858478674102',
    projectId: 'boardlyapp-85c68',
    storageBucket: 'boardlyapp-85c68.firebasestorage.app',
  );
}

