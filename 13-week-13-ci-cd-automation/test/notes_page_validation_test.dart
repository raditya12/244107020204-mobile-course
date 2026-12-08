import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week13_ai_notes/core/failures.dart';
import 'package:week13_ai_notes/features/notes/presentation/providers/notes_providers.dart';
import 'package:week13_ai_notes/features/posts/presentation/providers/posts_providers.dart';
import 'package:week13_ai_notes/features/settings/presentation/providers/settings_providers.dart';
import 'package:week13_ai_notes/main.dart';

import 'helpers/fakes.dart';

/// Pengujian widget halaman catatan: input tidak valid, simpan sukses,
/// dan keadaan error saat database gagal dibaca.
void main() {
  Future<void> pumpApp(WidgetTester tester, FakeNoteRepository notes) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(notes),
          postRepositoryProvider.overrideWithValue(FakePostRepository()),
          prefsRepositoryProvider.overrideWithValue(FakePrefsRepository()),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('judul kosong ditolak dan tidak menyimpan catatan', (
    tester,
  ) async {
    final repo = FakeNoteRepository();
    await pumpApp(tester, repo);

    await tester.tap(find.text('Tambah catatan'));
    await tester.pumpAndSettle();

    // Hanya isi kolom isi, judul dibiarkan kosong (input tidak valid).
    await tester.enterText(
      find.widgetWithText(TextField, 'Isi catatan'),
      'Isi tanpa judul',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    // Dialog tetap terbuka dan tidak ada catatan tersimpan.
    expect(find.text('Simpan'), findsOneWidget);
    expect((await repo.fetchNotes()).notes, isEmpty);
  });

  testWidgets('judul valid menyimpan catatan dan menampilkannya', (
    tester,
  ) async {
    final repo = FakeNoteRepository();
    await pumpApp(tester, repo);

    await tester.tap(find.text('Tambah catatan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Judul'),
      'Belajar pengujian',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Isi catatan'),
      'Menulis unit dan widget test.',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Belajar pengujian'), findsOneWidget);
    expect((await repo.fetchNotes()).notes, hasLength(1));
  });

  testWidgets('database gagal dibaca menampilkan error dan tombol coba lagi', (
    tester,
  ) async {
    final repo = FakeNoteRepository(
      fetchFailure: const LocalFailure('db terkunci'),
    );
    await pumpApp(tester, repo);

    expect(find.text('Gagal membaca database.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}
