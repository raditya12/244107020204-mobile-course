import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week13_ai_notes/features/notes/presentation/providers/notes_providers.dart';
import 'package:week13_ai_notes/features/posts/presentation/providers/posts_providers.dart';
import 'package:week13_ai_notes/features/settings/presentation/providers/settings_providers.dart';
import 'package:week13_ai_notes/main.dart';

import 'helpers/fakes.dart';

/// Pengujian widget halaman pengaturan: menyimpan API key lewat UI dan
/// menolak input kosong.
void main() {
  Future<FakePrefsRepository> pumpSettings(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = FakePrefsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(FakeNoteRepository()),
          postRepositoryProvider.overrideWithValue(FakePostRepository()),
          prefsRepositoryProvider.overrideWithValue(prefs),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    return prefs;
  }

  testWidgets('menyimpan API key menampilkan prefix tersimpan', (tester) async {
    final prefs = await pumpSettings(tester);

    await tester.enterText(
      find.byKey(const Key('api-key-input')),
      'AIzaSyContohKeyUji',
    );
    await tester.tap(find.byKey(const Key('api-key-save')));
    await tester.pumpAndSettle();

    expect(prefs.apiKey, 'AIzaSyContohKeyUji');
    expect(find.text('Tersimpan: AIzaSy...'), findsOneWidget);
  });

  testWidgets('API key kosong tidak mengubah penyimpanan', (tester) async {
    final prefs = await pumpSettings(tester);

    await tester.tap(find.byKey(const Key('api-key-save')));
    await tester.pumpAndSettle();

    expect(prefs.apiKey, isNull);
    expect(
      find.text('Belum diatur. Key disimpan lokal di perangkat ini.'),
      findsOneWidget,
    );
  });
}
