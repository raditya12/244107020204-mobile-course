import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week12_ai_notes/features/settings/data/repositories/prefs_repository_impl.dart';

/// Pengujian unit repository preferensi dengan SharedPreferences tiruan.
///
/// Ini menguji penyimpanan nyata (bukan fake), termasuk pemangkasan spasi
/// pada API key dan nilai default saat belum pernah disimpan.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('API key default null sebelum diatur', () async {
    final repo = PrefsRepositoryImpl();
    final result = await repo.getApiKey();
    expect(result.failure, isNull);
    expect(result.apiKey, isNull);
  });

  test('setApiKey menyimpan dan memangkas spasi', () async {
    final repo = PrefsRepositoryImpl();
    final saved = await repo.setApiKey('  AIzaSyContohKey  ');
    expect(saved.ok, isTrue);

    final result = await repo.getApiKey();
    expect(result.apiKey, 'AIzaSyContohKey');
  });

  test('tema gelap tersimpan dan terbaca kembali', () async {
    final repo = PrefsRepositoryImpl();
    expect((await repo.getDarkMode()).darkMode, isFalse);

    await repo.setDarkMode(true);
    expect((await repo.getDarkMode()).darkMode, isTrue);
  });

  test('markOpenedNow mengisi waktu terakhir dibuka', () async {
    final repo = PrefsRepositoryImpl();
    expect((await repo.getLastOpened()).lastOpened, isNull);

    await repo.markOpenedNow();
    final lastOpened = (await repo.getLastOpened()).lastOpened;
    expect(lastOpened, isNotNull);
    expect(DateTime.tryParse(lastOpened!), isNotNull);
  });
}
