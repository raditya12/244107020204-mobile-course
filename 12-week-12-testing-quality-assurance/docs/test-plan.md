# Rencana Pengujian — Jobsheet 12

**Tanggal:** 16 November 2026
**Project:** `week12_ai_notes` (basis: project Minggu 11)
**Fitur utama yang diuji:** catatan offline (tambah/cari/detail), sinkronisasi,
bacaan API cache-first, pengaturan API key, asisten AI.

## 1. Piramida pengujian yang dipakai

| Lapis | Jumlah file | Fokus |
|---|---|---|
| Unit | 12 | Aturan bisnis, use case, model, parsing, repository (SQLite in-memory), provider |
| Widget | 8 | Tampilan + interaksi: validasi input, empty/error state, dialog, pencarian |
| Integrasi | 1 | Alur utama lintas lapisan di perangkat |

Prinsip: unit paling banyak dan tercepat; widget untuk perilaku yang dilihat
pengguna; integrasi hanya untuk alur utama agar biaya pemeliharaan wajar.

## 2. Skenario wajib (sukses, kasus tepi, kegagalan)

| # | Perilaku | Jenis | Skenario | File test | Harapan |
|---|---|---|---|---|---|
| 1 | Validasi judul catatan | Unit | Judul kosong / spasi saja | `note_usecases_test.dart` | `ValidationFailure`, repository tidak dipanggil |
| 2 | Validasi judul catatan | Widget | Dialog tambah dengan judul kosong | `notes_page_validation_test.dart` | Dialog tetap terbuka, tidak ada catatan tersimpan |
| 3 | Tambah catatan | Widget | Judul + isi valid | `notes_page_validation_test.dart` | Catatan muncul di daftar |
| 4 | Tambah catatan | Integrasi | Alur nyata di perangkat | `integration_test/app_test.dart` | Catatan tersimpan ke SQLite dan tampil |
| 5 | Baca catatan gagal | Widget | Repository melempar `LocalFailure` | `notes_page_validation_test.dart` | Pesan "Gagal membaca database." + "Coba lagi" |
| 6 | Detail catatan | Widget | Ditemukan / tidak ditemukan | `note_detail_test.dart` | Judul+isi tampil / pesan "tidak ditemukan" |
| 7 | Pencarian | Unit | Case-insensitive, trim, query kosong, tidak cocok, judul saja | `search_notes_test.dart` | Sesuai aturan filter |
| 8 | Pencarian | Widget | Query cocok lalu tidak cocok | `search_widget_test.dart` | Hasil tersaring + empty state |
| 9 | Pagination | Unit | Tambah halaman, batas total, total < 1 halaman | `posts_pagination_test.dart` | Tidak melebihi total, berhenti tepat |
| 10 | Pagination | Widget | Scroll 25 bacaan | `rebuild_perf_test.dart` | Bertahap hingga "Semua 25 bacaan ditampilkan" |
| 11 | Sinkronisasi | Unit | Mode offline | `sync_notes_test.dart`, `notes_sync_notifier_test.dart` | `NetworkFailure`, antrean utuh |
| 12 | Sinkronisasi | Unit | Sukses | `notes_sync_notifier_test.dart` | Semua dirty → tersinkron, count 0 |
| 13 | Cache bacaan | Unit | Simpan lalu baca, timpa cache | `post_repository_impl_test.dart` | Data konsisten, tidak menumpuk |
| 14 | Jaringan bacaan | Unit | JSON valid / gagal koneksi (adapter palsu) | `post_repository_impl_test.dart` | Ter-parse / `NetworkFailure` |
| 15 | Asisten AI | Unit | Tanpa API key, sukses, 401, 500 | `gemini_assistant_repository_test.dart` | Failure tepat; request memuat system prompt |
| 16 | Asisten AI | Widget | Kirim pesan, gagal lalu retry, offline | `chat_widget_test.dart` | Balasan/error/fallback sesuai |
| 17 | Pengaturan | Unit | API key trim, tema, waktu buka | `prefs_repository_test.dart`, `settings_providers_test.dart` | Tersimpan dan terbaca |
| 18 | Pengaturan | Widget | Simpan API key / kosong | `settings_api_key_test.dart` | Prefix tampil / tidak berubah |
| 19 | Fungsi murni | Unit | Format waktu, parse id rute | `format_test.dart` | Format tepat; id invalid `null` |

Kasus tepi dan kegagalan ada di #1, #5, #7 (query kosong), #9 (total < 1
halaman), #11, #14, #15 (401/500), #18 (input kosong).

## 3. Dependensi yang diganti fake

| Dependensi nyata | Pengganti | Alasan |
|---|---|---|
| `NoteRepository` (SQLite) | `FakeNoteRepository` | Data terkendali; bisa mensimulasikan `fetchFailure`, `writeFailure`, `deleteFailure` |
| `PostRepository` (SQLite + Dio) | `FakePostRepository` + adapter Dio palsu | Tanpa jaringan; sukses/gagal deterministik |
| `PrefsRepository` (SharedPreferences) | `FakePrefsRepository` / `SharedPreferences.setMockInitialValues` | Cepat dan tidak menyentuh disk |
| `AssistantRepository` (Gemini) | `FakeAssistantRepository` + adapter Dio palsu | Tanpa API key dan tanpa biaya |

## 4. Perintah

```bash
flutter analyze
dart format --output=none --set-exit-if-changed lib test integration_test
flutter test
flutter test --coverage
flutter test integration_test/app_test.dart -d <device_id>
```

## 5. Di luar cakupan (disengaja)

| Bagian | Alasan |
|---|---|
| `lib/infrastructure/database/db.dart`, `database_factory_io.dart` | Membutuhkan platform/perangkat; jalur ini dicakup pengujian integrasi, sedangkan logika repository diuji dengan database in-memory |
| Tampilan piksel-per-piksel (golden test) | Tidak memberi nilai tambah untuk jobsheet ini; UI diuji lewat perilaku (teks, tombol, state) |
