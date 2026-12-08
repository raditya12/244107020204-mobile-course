# Laporan Jobsheet Minggu 12

## Pengujian dan Jaminan Kualitas

**Mata kuliah:** Pemrograman Mobile
**Nama:** Raditya Riefki
**NIM:** 244107020204
**Kelas:** TI-3E
**Tanggal:** 16 November 2026

Project kerja: kode aplikasi di folder ini (lihat [`lib/`](lib)), salinan
project Minggu 11 ([`11-week-11-performance-optimization`](../11-week-11-performance-optimization)).
Week 12 tidak mengubah perilaku aplikasi; fokusnya menambah pengujian,
mengukur cakupan, dan mencatat temuan.

## Ringkasan hasil

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | `No issues found!` |
| `dart format --set-exit-if-changed` | exit 0 |
| `flutter test` | **87 test hijau** (26 file test) |
| Test baru Minggu 12 | **43 test** di 12 file baru |
| Cakupan baris | **88,4%** (731/827 baris) |
| `flutter test integration_test/app_test.dart -d <device>` | **Belum dapat dijalankan di mesin ini** (kendala dijelaskan di bawah) |
| Bukti alur end-to-end | Dijalankan pada aplikasi web nyata via browser otomatis (Playwright) |

## Skenario pengujian

Rincian lengkap (19 skenario, termasuk kasus tepi dan kegagalan) ada di
[`docs/test-plan.md`](docs/test-plan.md). Ringkasannya:

| Kategori | Skenario | File test |
|---|---|---|
| Sukses | Tambah catatan lewat dialog → tampil di daftar | `notes_page_validation_test.dart`, `integration_test/app_test.dart` |
| Sukses | Pencarian case-insensitive dan trim | `search_notes_test.dart`, `search_widget_test.dart` |
| Sukses | Sinkronisasi menandai semua dirty → 0 | `notes_sync_notifier_test.dart` |
| Sukses | Cache bacaan disimpan, dibaca, dan ditimpa (tidak menumpuk) | `post_repository_impl_test.dart` |
| Sukses | Asisten AI memuat system prompt + pertanyaan lalu membaca balasan | `gemini_assistant_repository_test.dart` |
| Sukses | Simpan API key menampilkan prefix tersimpan | `settings_api_key_test.dart` |
| Kasus tepi | Query kosong/spasi, total bacaan < 1 halaman, `parseNoteId` invalid | `search_notes_test.dart`, `posts_pagination_test.dart`, `format_test.dart` |
| Kegagalan | Judul kosong ditolak, dialog tidak menutup | `notes_page_validation_test.dart` |
| Kegagalan | Database gagal dibaca → pesan + tombol coba lagi | `notes_page_validation_test.dart` |
| Kegagalan | Mode offline menolak sinkronisasi, antrean utuh | `sync_notes_test.dart`, `notes_sync_notifier_test.dart` |
| Kegagalan | Jaringan bacaan gagal → `NetworkFailure` | `post_repository_impl_test.dart` |
| Kegagalan | Asisten AI: tanpa key, HTTP 401, HTTP 500 | `gemini_assistant_repository_test.dart` |
| Kegagalan | Chat gagal → pesan ramah + retry berhasil | `chat_widget_test.dart` |

## Pengujian integrasi

File: [`integration_test/app_test.dart`](integration_test/app_test.dart).
Alur yang diuji: buka aplikasi → tambah catatan lewat dialog → catatan tampil
→ cari judulnya → hapus pencarian → toggle mode offline.

**Kendala eksekusi di mesin ini** (jobsheet mengizinkan penjelasan bila tidak
dapat dijalankan di perangkat):

```text
flutter test integration_test/app_test.dart -d windows
# Failed to load ...: Unable to find suitable Visual Studio toolchain.

flutter test integration_test/app_test.dart -d chrome
# Web devices are not supported for integration tests yet.
```

Penyebab: tidak tersedia toolchain Visual Studio untuk build Windows desktop,
tidak ada emulator/Android SDK, dan Flutter belum mendukung `flutter test`
integrasi di web. Perintah yang digunakan tetap dicatat agar dapat dijalankan
di perangkat/emulator yang tersedia.

Sebagai bukti bahwa alur tersebut berjalan pada aplikasi nyata, alur yang sama
dijalankan pada build web lewat browser otomatis (Playwright) dan
didokumentasikan di `screenshots/`.

## Cakupan kode

Dihasilkan dengan `flutter test --coverage`. Rincian per file:
[`coverage/summary.md`](coverage/summary.md) (data mentah:
[`coverage/lcov.info`](coverage/lcov.info)).

**Total: 731/827 baris (88,4%)**, naik dari 79,0% sebelum penambahan test
Minggu 12.

| File | Cakupan | Catatan |
|---|---:|---|
| `features/assistant/data/repositories/gemini_assistant_repository.dart` | 100% | Naik dari 47,5% setelah uji request/401/500 dengan adapter palsu |
| `features/posts/data/models/post_model.dart` | 100% | Sebelumnya 0% |
| `features/posts/data/repositories/post_repository_impl.dart` | 86,8% | Sebelumnya 0%; jalur cache + jaringan teruji |
| `features/notes/presentation/pages/notes_page.dart` | 89,6% | Validasi, error state, pagination |
| `features/notes/presentation/providers/notes_providers.dart` | 85,7% | Notifier sinkronisasi teruji |
| `features/notes/presentation/pages/note_detail_page.dart` | 77,8% | Cabang retry error belum diuji |
| `features/settings/data/repositories/prefs_repository_impl.dart` | 75% | Cabang `catch` SharedPreferences sulit disimulasikan |
| `infrastructure/database/db.dart`, `database_factory_io.dart` | 0% | Bergantung platform; dicakup integrasi, logika repository diuji in-memory |

## Bukti mesin

```text
flutter analyze
No issues found!

dart format --output=none --set-exit-if-changed lib test integration_test
exit 0

flutter test
00:26 +87: All tests passed!

flutter test --coverage
Total 731/827 baris = 88,4%
```

## Temuan yang belum terselesaikan

1. **Pengujian integrasi belum dieksekusi** di mesin ini karena tidak ada
   toolchain Visual Studio, emulator Android, maupun dukungan integrasi web.
   File test siap dan perintahnya terdokumentasi.
2. **`db.dart` dan `database_factory_io.dart` 0%**: bergantung platform.
   Logika repository sudah diuji memakai database in-memory; jalur pembukaan
   database nyata menunggu eksekusi integrasi di perangkat.
3. **Cabang retry error di `note_detail_page.dart`** (77,8%) belum diuji
   karena membutuhkan repository yang gagal sekali lalu pulih.
4. **Cabang `catch` pada `PrefsRepositoryImpl`** tidak dapat dipicu dengan
   `SharedPreferences.setMockInitialValues`, sehingga cakupannya 75%.

## Struktur folder Week 12

```text
12-week-12-testing-quality-assurance/
├── README.md
├── lib/                     (kode aplikasi, perilaku tidak diubah)
├── test/                    (26 file, 87 test)
│   ├── format_test.dart
│   ├── posts_pagination_test.dart
│   ├── prefs_repository_test.dart
│   ├── refresh_posts_test.dart
│   ├── post_model_test.dart
│   ├── post_repository_impl_test.dart
│   ├── gemini_assistant_repository_test.dart
│   ├── notes_sync_notifier_test.dart
│   ├── settings_providers_test.dart
│   ├── notes_page_validation_test.dart
│   ├── note_detail_test.dart
│   └── settings_api_key_test.dart
├── integration_test/
│   └── app_test.dart
├── coverage/
│   ├── lcov.info
│   └── summary.md
├── docs/
│   ├── test-plan.md
│   └── ai-log.md
└── screenshots/
```

## Refleksi

- **Bug apa yang paling mungkin terlewat tanpa pengujian yang saya tulis?**
  Tiga hal: (1) validasi judul kosong di dialog — tanpa widget test, tombol
  Simpan bisa saja menyimpan catatan tanpa judul; (2) keadaan database gagal
  dibaca — jalur error mudah rusak tanpa terasa saat demo; (3) cache bacaan
  yang menumpuk alih-alih ditimpa — tanpa test repository, daftar bisa
  berisi duplikat setelah refresh kedua. Ketiganya kini punya test yang
  benar-benar gagal bila perilakunya rusak (dibuktikan juga oleh test
  `parseNoteId` yang sempat merah karena ekspektasi salah).
- **Bagian mana yang perlu fake, dan bagaimana fake membuat pengujian lebih
  konsisten?** Semua sumber data: `NoteRepository`, `PostRepository`,
  `PrefsRepository`, dan `AssistantRepository`, plus adapter Dio palsu untuk
  HTTP. Dengan fake, hasil sukses/gagal bisa ditentukan persis (mis.
  `fetchFailure`, HTTP 401/500) tanpa jaringan, tanpa API key, dan tanpa
  biaya; pengujian jadi cepat, deterministik, dan tidak bergantung pada isi
  server.
- **Apa perbedaan nilai pengujian widget dan integrasi pada fitur ini?**
  Widget test cepat dan presisi untuk state serta interaksi (dialog,
  empty/error state, pencarian) karena semua dependensi palsu — tetapi tidak
  membuktikan wiring nyata seperti plugin SQLite, router, dan database file.
  Integrasi memakai aplikasi dan SQLite sungguhan sehingga menangkap masalah
  yang tidak terlihat di widget test; biayanya lambat dan butuh perangkat.
  Karena itu alur utama diuji sekali secara integrasi, sisanya di widget/unit.

## Referensi

- [Jobsheet Minggu 12](https://jti-polinema.github.io/flutter-codelab/12-minggu-12-testing-quality-assurance/index.html)
- [Testing Flutter apps](https://docs.flutter.dev/testing/overview)
- [Integration testing](https://docs.flutter.dev/testing/integration-tests)
- [`docs/test-plan.md`](docs/test-plan.md) — 19 skenario dan pemetaan file test.
- [`docs/ai-log.md`](docs/ai-log.md) — usulan AI, kesalahan yang tertangkap test, keputusan.
- [`coverage/summary.md`](coverage/summary.md) — cakupan per file.