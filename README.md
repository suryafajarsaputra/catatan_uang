# Catatan Uang

1. Buat proyek: `flutter create --platforms=android catatan_uang`
2. Salin folder `lib/` dari zip ini ke proyek (timpa main.dart). Hapus `test/widget_test.dart`.
3. `flutter pub add firebase_core firebase_auth cloud_firestore google_fonts intl pdf printing`
4. Di Firebase Console: buat proyek (paket Spark), aktifkan Authentication > Email/Password,
   buat Firestore (region asia-southeast2), lalu tempel isi `firestore.rules` di tab Rules.
5. `npm i -g firebase-tools && firebase login`
   `dart pub global activate flutterfire_cli && flutterfire configure`
6. Jalankan: `flutter run`. Buat APK: `flutter build apk --release`
