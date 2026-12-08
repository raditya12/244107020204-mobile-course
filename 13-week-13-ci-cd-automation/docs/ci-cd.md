# CI/CD Pipeline — Jobsheet 13

**Tanggal:** 8 Desember 2026
**Project:** `week13_ai_notes` (basis: project Minggu 12)
**Workflow:** `.github/workflows/flutter-ci.yml` (root repository)

## 1. Alur pipeline

```text
push / pull_request ke main
        |
        v
  [verify]  checkout -> Flutter 3.47.1 -> pub get
            -> dart format --set-exit-if-changed
            -> flutter analyze --fatal-infos
            -> flutter test --coverage
            -> upload artifact coverage-report
        |
        v (hanya jika verify lulus)
  [build-android]  setup Java 17 -> Flutter 3.47.1 -> pub get
            -> flutter build apk --release
            -> flutter build appbundle --release
            -> upload artifact android-builds (APK + AAB, retensi 7 hari)
```

## 2. Keputusan konfigurasi

| Keputusan | Nilai | Alasan |
|---|---|---|
| Event | `push` + `pull_request` ke `main`, `workflow_dispatch` | Memeriksa perubahan sebelum merge dan setelah masuk branch utama; tombol manual untuk demo |
| Permission | `contents: read` | Job hanya membaca kode; tidak butuh izin tulis |
| Concurrency | grup per workflow+ref, `cancel-in-progress: true` | Push berturut-turut tidak menumpuk run usang dan menghemat menit runner |
| Versi Flutter | dipin `3.47.1` | Reproducible; menghindari kegagalan mendadak saat Flutter stable rilis baru (pernah terjadi di Minggu 11) |
| Format | `--set-exit-if-changed` | Gaya kode dipaksa konsisten oleh mesin, bukan review manual |
| Analyze | `--fatal-infos` | Bahkan `info` menggagalkan pipeline, sehingga tidak ada utang lint |
| Test | `--coverage` + upload artifact | Bukti cakupan tersimpan bersama run |
| Build | APK **dan** AAB | APK untuk uji internal, AAB untuk alur Google Play |
| Artefak | `if-no-files-found: error`, retensi 7 hari | Build dianggap gagal bila file tidak dihasilkan; artefak tidak menumpuk selamanya |

## 3. Versioning

| Item | Nilai |
|---|---|
| Versi saat ini | `1.3.0+13` (major.minor.patch+build) |
| Arti | Aplikasi 1.3.0, build number 13 (satu build per minggu praktikum) |
| Rencana berikutnya | `1.4.0+14` untuk fitur Week 14; patch `1.3.1+14` bila hanya perbaikan bug |
| Tag | `v1.3.0` pada commit yang lolos pipeline (source, log, dan artefak dapat ditelusuri) |

Aturan yang dipakai: major untuk perubahan tidak kompatibel, minor untuk fitur
baru yang kompatibel, patch untuk perbaikan. Build number selalu naik untuk
setiap unggahan baru, termasuk build dari CI.

## 4. Risiko keamanan yang belum ditangani

| Risiko | Status | Rencana |
|---|---|---|
| Release APK/AAB saat ini ditandatangani dengan **debug key** (belum ada `signingConfig` release) | Belum ditangani | Buat keystore rilis, simpan sebagai GitHub Secrets (`KEYSTORE_BASE64`, `KEY_ALIAS`, `KEY_PASSWORD`, `STORE_PASSWORD`), dan hanya injeksikan pada workflow rilis yang dibatasi |
| Artefak APK/AAB dapat diunduh siapa pun yang punya akses repo | Diterima (repo publik) | Untuk rilis nyata, batasi artefak pada environment/release bertanda tangan |
| Tidak ada pin commit untuk actions pihak ketiga | Belum ditangani | Pin ke SHA commit (bukan tag) untuk supply-chain hardening |
| Tidak ada scan dependency/secret | Belum ditangani | Tambah `dependabot` dan `gitleaks`/secret scanning |
| `--dart-define` bukan tempat menyimpan secret | Dokumentasi | Secret hanya lewat GitHub Secrets; nilai yang dikompilasi ke klien dianggap publik |
| Pull request dari fork tidak mendapat secrets | Diketahui | Jangan pernah menaruh material signing di workflow `pull_request` |

## 5. Batasan yang disadari

- Build sukses **bukan** berarti siap rilis: signing, ikon, izin, dan uji
  perangkat tetap perlu ditinjau manusia.
- Workflow ini **tidak** mengunggah ke Play Store (belum ada jalur CD ke
  distribusi).
- Pengujian integrasi tidak dijalankan di CI karena butuh emulator/perangkat;
  CI menjalankan unit + widget test (87 test).
