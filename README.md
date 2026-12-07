# Hitung Cepat

Aplikasi mobile Flutter untuk melatih kecepatan dan ketajaman berhitung otak.

## Fitur
- **Operasi Matematika**: Penjumlahan (`+`), Pengurangan (`−`), Perkalian (`×`), Pembagian (`÷`), dan Persenan (`%`), bisa dipilih satu atau dicampur.
- **Panel Hafalan Perkalian 1–10**: Panel khusus untuk membaca & mengingat perkalian `1 × 1` hingga `10 × 10` (tampilan per angka, semua tabel, maupun matriks `10×10`).
- **Tingkat Angka Fleksibel**: Satuan (`1–9`), Puluhan (`10–99`), Ratusan (`100–999`), Ribuan (`1.000–9.999`), atau kombinasi campur bebas antara Angka 1 dan Angka 2.
- **Timer per Soal**: Dapat diatur dari `1` hingga `10` menit per soal.
- **Sesi Tanpa Henti**: Soal acak terus berjalan hingga pengguna menekan tombol **Stop** atau keluar aplikasi.
- **Animasi Feedback**: Efek kilau & centang saat jawaban benar, serta animasi getar & koreksi jawaban saat salah atau waktu habis.
- **Ringkasan Sesi**: Menampilkan total soal, akurasi, streak terbaik, rata-rata waktu jawab, dan riwayat soal.

## Build Otomatis via GitHub Actions
Setiap push ke branch `main` atau `master` (atau dijalankan manual lewat tab **Actions**) akan otomatis menjalankan:
1. `flutter analyze`
2. `flutter test`
3. `flutter build apk --release`
4. Mengunggah file APK (`hitung-cepat-release-apk`) pada halaman run GitHub Actions.
