# AI Log — Jobsheet 12

**Tanggal:** 16 November 2026
**Asisten:** OpenCode (AI coding assistant)
**Project basis:** `11-week-11-performance-optimization`
**Project kerja:** `12-week-12-testing-quality-assurance`
**Fokus:** pengujian unit, widget, dan integrasi + cakupan kode

## 1. Prompt 5 slot

```text
Peran: senior Flutter developer sekaligus QA engineer.
Konteks: project week12_ai_notes (salinan Minggu 11), Clean Architecture,
Riverpod 3, SQLite, Dio; sudah ada 44 test lama.
Tugas: tambahkan pengujian unit, widget, dan integrasi untuk fitur utama,
termasuk satu kasus tepi dan satu kegagalan; ukur cakupan.
Batas: jangan ubah perilaku aplikasi; test harus benar-benar gagal bila
fitur rusak (bukan sekadar lulus); jangan mengandalkan jaringan nyata.
Output: daftar skenario (sukses/tepi/gagal), file test, hasil
flutter test --coverage, dan temuan yang belum terselesaikan.
```

### Konteks yang ditempel

Struktur `lib/` (fitur notes, posts, settings, assistant), daftar test yang
sudah ada beserta cakupannya, dan `docs/test-plan.md`. Tidak ada token/secret
yang ditempel.

## 2. Output awal AI (daftar skenario)

AI mengusulkan 19 skenario (lihat `docs/test-plan.md`) dan file test baru:

1. Unit: `format_test.dart`, `posts_pagination_test.dart`,
   `prefs_repository_test.dart`, `refresh_posts_test.dart`,
   `post_model_test.dart`, `post_repository_impl_test.dart`,
   `gemini_assistant_repository_test.dart`, `notes_sync_notifier_test.dart`,
   `settings_providers_test.dart`.
2. Widget: `notes_page_validation_test.dart`, `note_detail_test.dart`,
   `settings_api_key_test.dart`.
3. Integrasi: `integration_test/app_test.dart` (tambah catatan → cari →
   toggle offline).

## 3. Verifikasi (dan kesalahan AI yang tertangkap)

| Langkah | Hasil |
|---|---|
| Menjalankan test baru satu per satu | 17 unit + 7 widget lulus; **1 ekspektasi salah** (lihat di bawah) |
| Menjalankan suite penuh | 68 test lulus (sebelum tambahan model/repository/API) |
| Cakupan awal | 79.0% (827 baris, 653 diuji) |
| Menambah test model + repository posts + Gemini + notifier | Cakupan 88.4% (827 baris, 731 diuji), 87 test lulus |
| Integration test di perangkat | **Gagal dijalankan di mesin ini** (lihat bagian 4) |
| Analisis statis | `flutter analyze` bersih |

### Kesalahan AI yang dibuktikan test

AI menulis ekspektasi:

```dart
test('kasus tepi: spasi tidak di-trim sehingga dianggap tidak valid', () {
  expect(parseNoteId(' 7 '), isNull);
});
```

Test **merah**:

```text
Expected: null
  Actual: <7>
Failing tests: test/format_test.dart: parseNoteId kasus tepi
```

Akar masalah: dokumentasi Dart menyebut `int.parse`/`int.tryParse`
mengizinkan whitespace di awal dan akhir angka. Asumsi AI salah; ekspektasi
diperbaiki menjadi `expect(parseNoteId(' 7 '), 7)` dan test hijau. Pelajaran:
test yang baik justru menangkap kesalahan penulis/AI, bukan menyesuaikan diri
dengan kode.

## 4. Kendala lingkungan: pengujian integrasi

`integration_test/app_test.dart` sudah ditulis, tetapi tidak dapat
dieksekusi di mesin ini:

```text
flutter test integration_test/app_test.dart -d windows
# Failed to load ...: Unable to find suitable Visual Studio toolchain.

flutter test integration_test/app_test.dart -d chrome
# Web devices are not supported for integration tests yet.
```

Penyebab: tidak ada toolchain Visual Studio (Windows desktop), tidak ada
emulator/Android SDK, dan Flutter belum mendukung `flutter test` integrasi di
web. Perintah yang digunakan tetap dicatat di README agar dapat dijalankan di
perangkat/emulator yang tersedia.

Sebagai bukti alur end-to-end yang benar-benar dijalankan, aplikasi web nyata
diuji lewat browser otomatis (Playwright): tambah catatan → catatan tampil →
cari → toggle offline. Screenshot hasil ada di `screenshots/`. Ini bukan
pengganti `integration_test`, tetapi bukti bahwa alur yang sama berjalan pada
aplikasi nyata.

## 5. Keputusan terhadap usulan AI

| # | Usulan AI | Keputusan | Alasan |
|---|---|---|---|
| 1 | Tambah 19 skenario termasuk kasus tepi dan gagal | Diterima | Menutup celah nyata (error state, validasi, 401/500, cache timpa) |
| 2 | Uji `parseNoteId(' 7 ')` = `null` | **Ditolak (salah)** | Test merah membuktikan hasilnya `7`; ekspektasi diperbaiki |
| 3 | Uji jaringan dengan memanggil API sungguhan | **Ditolak** | Lambat dan tidak deterministik; diganti adapter Dio palsu |
| 4 | Golden test untuk seluruh halaman | Ditolak | Biaya pemeliharaan tinggi, nilai rendah untuk jobsheet; UI diuji lewat perilaku |
| 5 | Memaksa integrasi jalan di web dengan `flutter drive` + chromedriver | Ditolak (tidak tersedia) | chromedriver tidak terpasang; kendala didokumentasikan sesuai jobsheet |
| 6 | Mengejar cakupan 100% dengan test tanpa asersi bermakna | Ditolak | Cakupan adalah petunjuk, bukan target; `db.dart` bergantung platform |

## 6. Bukti mesin

```text
flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test integration_test
exit 0

flutter test
00:26 +87: All tests passed!

flutter test --coverage
Total 731/827 baris = 88.4%
```

## 7. Checklist verifikasi mandiri

- [x] Skenario sukses, kasus tepi, dan kegagalan tercatat di `test-plan.md`.
- [x] Test benar-benar gagal saat perilaku salah (bukti: ekspektasi
      `parseNoteId` merah sebelum diperbaiki).
- [x] Tidak ada test yang bergantung pada jaringan nyata.
- [x] `flutter analyze` bersih dan seluruh test hijau.
- [x] Cakupan diukur dan dibaca sebagai petunjuk, bukan target.
- [x] Kendala integration test dijelaskan beserta perintahnya.
