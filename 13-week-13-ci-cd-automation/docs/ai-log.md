# AI Log — Jobsheet 13

**Tanggal:** 8 Desember 2026
**Asisten:** OpenCode (AI coding assistant)
**Project basis:** `12-week-12-testing-quality-assurance`
**Project kerja:** `13-week-13-ci-cd-automation`
**Fokus:** pipeline CI/CD GitHub Actions (format, analyze, test, build APK/AAB, artefak)

## 1. Prompt 5 slot

```text
Peran: senior DevOps/Flutter engineer.
Konteks: repository praktikum berisi banyak folder mingguan; project
week13_ai_notes adalah salinan Minggu 12 (Clean Architecture, Riverpod,
SQLite, 87 test) di folder 13-week-13-ci-cd-automation.
Tugas: buat workflow GitHub Actions untuk format, analyze, test, build
APK + AAB, dan unggah keduanya sebagai artefak.
Batas: branch utama main; permission minimum; jangan menaruh secret atau
keystore di repository; versi Flutter harus reproducible.
Output: file workflow, penjelasan tiap langkah, rencana versioning, dan
daftar risiko keamanan yang belum ditangani.
```

### Konteks yang ditempel

Struktur repository (folder mingguan), `pubspec.yaml` (versi, dependency),
daftar test yang ada, dan `ci.yml` lama yang memakai matrix. Tidak ada
token/secret yang ditempel.

## 2. Output awal AI

Draft workflow pertama:

```yaml
on: [push, pull_request]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: dart format --output=none --set-exit-if-changed .
      - run: flutter analyze
      - run: flutter test
      - run: flutter build apk --release
```

## 3. Verifikasi dan perbaikan terhadap draft

| # | Masalah pada draft | Perbaikan |
|---|---|---|
| 1 | `dart format .` memindai seluruh repository (termasuk folder minggu lain dan file generated) | Dibatasi ke `lib test integration_test` project Week 13 |
| 2 | `flutter analyze` tanpa `--fatal-infos`; `info` tidak menggagalkan CI | Ditambah `--fatal-infos` sesuai jobsheet |
| 3 | Flutter tidak dipin; pipeline bisa pecah saat stable rilis baru (terbukti di Minggu 11: semua job gagal karena lint baru) | Dipin `flutter-version: 3.47.1` + `cache: true` |
| 4 | Tidak ada `permissions` dan `concurrency` | Ditambah `contents: read` dan concurrency dengan `cancel-in-progress` |
| 5 | Hanya APK; jobsheet meminta APK **dan** AAB | Ditambah `flutter build appbundle --release` |
| 6 | Artefak tidak diunggah | `upload-artifact@v4` dengan `if-no-files-found: error`, retensi 7 hari |
| 7 | Build tidak menunggu test | `build-android` memakai `needs: verify` |
| 8 | Tidak ada Java untuk build Android | `actions/setup-java@v4` (temurin 17) |
| 9 | Workflow diletakkan di dalam folder minggu | Workflow asli di root `.github/workflows/flutter-ci.yml` (GitHub hanya membaca root); salinan di folder minggu untuk dokumentasi |

## 4. Bukti lokal sebelum push

```text
dart format --output=none --set-exit-if-changed lib test integration_test
Formatted 72 files (0 changed)

flutter analyze --fatal-infos
No issues found!

flutter test
00:24 +87: All tests passed!
```

Catatan: `flutter build apk` **tidak dapat dijalankan di mesin ini** karena
tidak ada Android SDK (`flutter doctor`: "Unable to locate Android SDK").
Build APK/AAB dibuktikan melalui runner GitHub Actions yang menyediakan
Android SDK; hasil dan artefaknya dicatat di README.

## 5. Keputusan terhadap usulan AI

| # | Usulan | Keputusan | Alasan |
|---|---|---|---|
| 1 | Format seluruh repository (`.`) | Ditolak | Memindai folder minggu lain dan file generated; lambat dan berisiko gagal karena kode minggu lama |
| 2 | Build hanya APK | Ditolak | Jobsheet meminta APK dan AAB |
| 3 | Menjalankan `flutter build` di job yang sama tanpa `needs` | Ditolak | Build mahal; jangan dibangun bila test gagal |
| 4 | Menyimpan keystore rilis di repository agar signing jalan | **Ditolak tegas** | Melanggar aturan keamanan; signing rilis harus lewat GitHub Secrets dan workflow terbatas |
| 5 | Menambah emulator + integration test di CI | Ditolak (ditunda) | Emulator di CI lambat dan flaky; unit + widget test (87) sudah memberi sinyal cepat |
| 6 | Pin actions ke SHA commit | Ditunda | Baik untuk hardening, dicatat sebagai risiko yang belum ditangani |

## 6. Checklist verifikasi mandiri

- [x] Workflow memuat format, analyze, test, build APK, build AAB, artefak.
- [x] Permission minimum (`contents: read`) dan concurrency.
- [x] Tidak ada secret/keystore di repository.
- [x] Pemeriksaan lokal dijalankan sebelum push.
- [x] Risiko keamanan yang belum tertangani didokumentasikan.
