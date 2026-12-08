import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week13_ai_notes/features/settings/presentation/providers/settings_providers.dart';

import 'helpers/fakes.dart';

/// Pengujian provider pengaturan: tema gelap, waktu terakhir dibuka,
/// dan API key tersimpan.
void main() {
  late FakePrefsRepository prefs;
  late ProviderContainer container;

  setUp(() {
    prefs = FakePrefsRepository(lastOpened: '2026-11-01T10:00:00.000');
    container = ProviderContainer(
      overrides: [prefsRepositoryProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
  });

  test('toggle tema gelap mengubah state dan tersimpan', () async {
    expect(await container.read(darkModeProvider.future), isFalse);

    await container.read(darkModeProvider.notifier).toggle();

    expect(await container.read(darkModeProvider.future), isTrue);
    expect(prefs.darkMode, isTrue);
  });

  test(
    'lastOpenedProvider mengembalikan sesi sebelumnya lalu menandai sesi ini',
    () async {
      final lastOpened = await container.read(lastOpenedProvider.future);

      expect(lastOpened, '2026-11-01T10:00:00.000');
      expect(prefs.markOpenedCalls, 1);
    },
  );

  test('apiKeyProvider mengembalikan key tersimpan', () async {
    prefs.apiKey = 'kunci-tersimpan';
    expect(await container.read(apiKeyProvider.future), 'kunci-tersimpan');
  });
}
