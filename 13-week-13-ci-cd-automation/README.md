# Laporan Jobsheet Minggu 13

## CI/CD dan Otomatisasi

**Mata kuliah:** Pemrograman Mobile
**Nama:** Raditya Riefki
**NIM:** 244107020204
**Kelas:** TI-3E
**Tanggal:** 8 Desember 2026

Project kerja: kode aplikasi di folder ini (lihat [`lib/`](lib)), salinan
project Minggu 12 ([`12-week-12-testing-quality-assurance`](../12-week-12-testing-quality-assurance))
dengan versi `1.3.0+13`. Week 13 tidak mengubah perilaku aplikasi; fokusnya
pipeline CI/CD di GitHub Actions.

## Bukti pipeline berjalan

| Item | Nilai |
|---|---|
| Workflow | `Flutter CI` (`.github/workflows/flutter-ci.yml`) |
| Run #1 | **completed successfully** (7m 35s), commit `fac473a` |
| Run #2 | **completed successfully** (6m 30s), commit `1f06a2c` — setelah migrasi `setup-java@v5` |
| URL run #2 | https://github.com/raditya12/244107020204-mobile-course/actions/runs/48012449557 |
| Job 1 | **Format, analyze, test** — sukses (1m 21s pada run #2) |
| Job 2 | **Build APK & AAB** — sukses (5m 4s pada run #2) |
| Artefak 1 | **`android-builds`** — 80,7 MB (APK + AAB), retensi 7 hari |
| Artefak 2 | **`coverage-report`** — 2,63 KB (`lcov.info`) |
| Workflow matrix `ci` | juga sukses (5 project, termasuk Week 13) |

Bukti visual: [`screenshots/00-actions-run-sukses.png`](screenshots/00-actions-run-sukses.png),
[`screenshots/01-artefak-apk-aab.png`](screenshots/01-artefak-apk-aab.png), dan
[`screenshots/02-actions-run-terbaru.png`](screenshots/02-actions-run-terbaru.png).

## Pipeline yang dibuat

```text
push / pull_request ke main  (atau workflow_dispatch manual)
        |
        v
[verify]  checkout -> Flutter 3.47.1 -> pub get
          -> dart format --output=none --set-exit-if-changed lib test integration_test
          -> flutter analyze --fatal-infos
          -> flutter test --coverage
          -> upload artifact coverage-report
        |
        v (hanya jika verify lulus)
[build-android]  Java 17 -> Flutter 3.47.1 -> pub get
          -> flutter build apk --release
          -> flutter build appbundle --release
          -> upload artifact android-builds (APK + AAB, retensi 7 hari)
          -> catat versi pubspec + commit SHA + ukuran file di log
```

| Keputusan | Nilai | Alasan |
|---|---|---|
| Event | `push`/`pull_request` ke `main` + `workflow_dispatch` | Periksa sebelum merge, setelah masuk main, dan bisa dijalankan manual untuk demo |
| Permission | `contents: read` | Job hanya membaca kode (least privilege) |
| Concurrency | per workflow+ref, `cancel-in-progress: true` | Run usang dibatalkan, menghemat menit runner |
| Flutter | dipin `3.47.1` | Reproducible (pernah gagal saat stable naik versi di Minggu 11) |
| Format | `--set-exit-if-changed` | Konsistensi gaya dipaksa mesin |
| Analyze | `--fatal-infos` | `info` pun menggagalkan pipeline |
| Build | APK + AAB | APK untuk uji internal, AAB untuk alur Play Store |
| Artefak | `if-no-files-found: error`, retensi 7 hari | Build dianggap gagal bila file tidak ada |

Detail keputusan dan risiko: [`docs/ci-cd.md`](docs/ci-cd.md).

## Status jobsheet

| Aspek | Status | Bukti |
|---|---|---|
| Workflow CI: format, analisis, test | Lulus | Job `Format, analyze, test` sukses (1m 35s) |
| Build APK dan AAB | Lulus | Job `Build APK & AAB` sukses (5m 52s) |
| Artefak APK/AAB tersimpan | Lulus | Artifact `android-builds` 80,7 MB |
| Dijalankan lewat push ke branch utama | Lulus | Run #1 pada commit `fac473a` |
| Commit dan hasil didokumentasikan | Lulus | Tabel bukti di atas + screenshot |
| Versioning didokumentasikan | Lulus | Bagian Versioning |
| Risiko keamanan didokumentasikan | Lulus | Bagian Risiko |
| Pemeriksaan lokal sebelum push | Lulus | format 0 changed, analyze bersih, 87 test |

## Versioning

| Item | Nilai |
|---|---|
| Versi saat ini | `1.3.0+13` |
| Arti | aplikasi 1.3.0, build number 13 |
| Rencana berikutnya | `1.4.0+14` untuk fitur Week 14; `1.3.1+14` bila hanya perbaikan bug |
| Tag rilis | `v1.3.0` pada commit yang lolos pipeline |

Build number naik setiap unggahan baru, termasuk build dari CI. Tag
menghubungkan source, log pipeline, dan artefak.

## Pemeriksaan yang dijalankan otomatis

1. `dart format --set-exit-if-changed` — gagal bila ada file tidak terformat.
2. `flutter analyze --fatal-infos` — gagal pada error/warning/info.
3. `flutter test --coverage` — 87 unit + widget test.
4. `flutter build apk --release` — gagal bila aplikasi tidak bisa dibangun.
5. `flutter build appbundle --release` — validasi format distribusi.
6. Upload artefak + log versi/commit/ukuran file.

## Risiko keamanan yang masih perlu ditangani

| Risiko | Status | Rencana |
|---|---|---|
| APK/AAB rilis masih ditandatangani **debug key** | Belum | Buat keystore rilis, simpan di GitHub Secrets (`KEYSTORE_BASE64`, `KEY_ALIAS`, `KEY_PASSWORD`, `STORE_PASSWORD`), injeksikan hanya di workflow rilis terbatas |
| Actions pihak ketiga belum dipin ke SHA commit | Belum | Pin ke SHA untuk supply-chain hardening |
| Belum ada scan secret/dependency | Belum | Tambah secret scanning + Dependabot |
| Artefak bisa diunduh siapa pun yang punya akses repo | Diterima (repo publik, isinya build lab) | Batasi artefak pada environment rilis untuk produk nyata |
| `--dart-define` bukan tempat secret | Dokumentasi | Nilai yang dikompilasi ke klien dianggap publik; secret hanya lewat GitHub Secrets |
| PR dari fork tidak mendapat secrets | Diketahui | Material signing tidak pernah ditaruh di workflow `pull_request` |

## Temuan dari run pertama (diperbaiki)

Run #1 memberi dua anotasi deprecation:

1. `actions/setup-java@v4` deprecated → dimigrasikan ke **v5**, dan run #2
   membuktikan pipeline tetap sukses tanpa anotasi tersebut.
2. `actions/checkout@v4` dan `actions/upload-artifact@v4` menargetkan Node 20
   (dipaksa jalan di Node 24) → masih berfungsi; dicatat sebagai risiko
   pemeliharaan untuk pembaruan berikutnya.

## Struktur folder Week 13

```text
13-week-13-ci-cd-automation/
├── README.md
├── .github/workflows/flutter-ci.yml   (salinan dokumentasi; workflow asli di root)
├── lib/                               (aplikasi, perilaku tidak diubah)
├── test/                              (87 test)
├── integration_test/
├── docs/
│   ├── ci-cd.md
│   └── ai-log.md
└── screenshots/
    ├── 00-actions-run-sukses.png
    ├── 01-artefak-apk-aab.png
    └── 02-actions-run-terbaru.png
```

Workflow yang benar-benar dijalankan GitHub ada di
[`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml)
pada root repository (GitHub hanya membaca `.github/workflows` di root).

## Refleksi

- **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
  Pipeline menangkap tiga kelas masalah tanpa review manual: gaya kode tidak
  konsisten (`dart format`), lint/info baru (`analyze --fatal-infos`), dan
  regresi perilaku (87 test). Yang paling nyata: saat Flutter stable naik
  versi, `analyze` di Minggu 11 gagal di semua project — sekarang versi dipin
  sehingga kegagalan seperti itu tidak lagi datang tiba-tiba.
- **Informasi apa yang dibutuhkan untuk menyelidiki build yang gagal?**
  Commit SHA, nama job dan step yang gagal, log step, versi Flutter/Java,
  serta artefak (log build + `lcov.info`). Karena itu workflow mencatat
  `version:` dari pubspec, commit SHA, dan ukuran file hasil build.
- **Bagian mana yang masih perlu persetujuan/pemeriksaan manual sebelum
  rilis?** Signing dengan keystore rilis, ikon/nama aplikasi, izin Android,
  uji di perangkat nyata, kebijakan privasi, dan unggahan ke Play Console.
  CI membuktikan build bisa dibuat dan test lulus, bukan bahwa aplikasi siap
  dipublikasikan.

## Referensi

- [Jobsheet Minggu 13](https://jti-polinema.github.io/flutter-codelab/13-minggu-13-ci-cd-automation/index.html)
- [GitHub Actions documentation](https://docs.github.com/actions)
- [Continuous delivery with Flutter](https://docs.flutter.dev/deployment/cd)
- [Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Using secrets in GitHub Actions](https://docs.github.com/actions/security-guides/using-secrets-in-github-actions)
- [`docs/ci-cd.md`](docs/ci-cd.md) — pipeline, versioning, risiko.
- [`docs/ai-log.md`](docs/ai-log.md) — prompt, draft AI, perbaikan.