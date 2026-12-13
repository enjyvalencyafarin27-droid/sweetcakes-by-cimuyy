# Sweetcakes Order

Aplikasi pemesanan kue untuk studi kasus Sweetcakes by Cimuyy, Jambi.

**Mahasiswa:** Enjy Valencya Farin  
**NIM:** 701240090  
**Kelas:** SI 5C  
**Mata kuliah:** Pemrograman Mobile (SIF65005)

## Fitur
- Registrasi, login, logout, dan pemulihan sesi melalui Firebase Authentication.
- Katalog REST API dengan loading, success, empty, error, tombol Coba Lagi, dan pencarian.
- Detail produk.
- Keranjang menggunakan Provider: tambah, kurang, hapus, kuantitas, dan total otomatis.
- Checkout dengan validasi nama, nomor WhatsApp, alamat/catatan, dan pembayaran.
- Riwayat transaksi permanen menggunakan SQLite.

## Catatan data katalog
Untuk prototipe integrasi REST API, proyek ini menggunakan DummyJSON (`https://dummyjson.com/products?limit=30`). Data tersebut adalah data demonstrasi, bukan katalog resmi Sweetcakes. Sebelum penilaian akhir, ganti endpoint di `lib/services/api_service.dart` dengan API katalog usaha yang disepakati dan sesuaikan format JSON pada `Product.fromJson`.

## Persiapan Firebase
1. Buat proyek di Firebase Console.
2. Tambahkan aplikasi Android dengan applicationId `id.ac.uinjambi.si5c.sweetcakes_order`.
3. Aktifkan Authentication > Sign-in method > Email/Password.
4. Pasang FlutterFire CLI (`dart pub global activate flutterfire_cli`), lalu jalankan `flutterfire configure` dari folder proyek dan pilih proyek Firebase yang dibuat. Perintah ini menghasilkan `lib/firebase_options.dart` dan konfigurasi platform.
5. Pastikan konfigurasi Firebase tersedia sebelum menjalankan aplikasi. Aplikasi memakai `DefaultFirebaseOptions.currentPlatform`.

## Menjalankan
```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

## Build APK
```bash
flutter build apk --release
```
Hasil: `build/app/outputs/flutter-apk/app-release.apk`.

## Struktur
```text
lib/
  main.dart
  models/
  providers/
  screens/
  services/
  widgets/
```

## Catatan penggunaan AI
ChatGPT digunakan untuk membantu menyusun kerangka kode, model data, integrasi Firebase Authentication, REST API, Provider, SQLite, dan dokumentasi awal. Mahasiswa wajib membaca, menguji, menyesuaikan, serta mampu menjelaskan kode sebelum dikumpulkan. Catat prompt utama dan perubahan mandiri pada laporan akhir.

## Screenshot, APK, dan video
Tambahkan minimal lima screenshot asli aplikasi ke folder `screenshots/`. Setelah APK dan video dibuat, masukkan tautan yang dapat diakses publik pada bagian ini.
