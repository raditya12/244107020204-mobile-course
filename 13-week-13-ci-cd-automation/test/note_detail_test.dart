import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week13_ai_notes/features/notes/domain/entities/note.dart';
import 'package:week13_ai_notes/features/notes/presentation/pages/note_detail_page.dart';
import 'package:week13_ai_notes/features/notes/presentation/providers/notes_providers.dart';

import 'helpers/fakes.dart';

/// Pengujian widget halaman detail catatan: data ditemukan dan tidak
/// ditemukan. Halaman dipompa langsung tanpa router penuh.
void main() {
  Future<void> pumpDetail(
    WidgetTester tester,
    FakeNoteRepository repo, {
    required int id,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [noteRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(home: NoteDetailPage(id: id)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan judul dan isi catatan yang ditemukan', (
    tester,
  ) async {
    final repo = FakeNoteRepository(
      seed: [
        Note(
          id: 7,
          title: 'Detail catatan uji',
          body: 'Isi detail yang dibaca dari SQLite.',
          updatedAt: DateTime(2026, 11, 9, 10, 15),
        ),
      ],
    );
    await pumpDetail(tester, repo, id: 7);

    expect(find.text('Detail catatan uji'), findsOneWidget);
    expect(find.text('Isi detail yang dibaca dari SQLite.'), findsOneWidget);
    expect(find.text('Tersinkron'), findsOneWidget);
  });

  testWidgets('menampilkan pesan bila catatan tidak ditemukan', (tester) async {
    await pumpDetail(tester, FakeNoteRepository(), id: 99);

    expect(find.text('Catatan tidak ditemukan.'), findsOneWidget);
  });
}
