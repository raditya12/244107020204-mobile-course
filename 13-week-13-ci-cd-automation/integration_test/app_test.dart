import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week13_ai_notes/main.dart' as app;

/// Pengujian integrasi alur utama pada perangkat/desktop:
/// tambah catatan -> catatan tampil -> cari catatan -> toggle offline.
///
/// Jalankan dengan:
///   flutter test integration_test/app_test.dart -d windows
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna menambah catatan lalu mencarinya', (tester) async {
    // Judul unik agar tidak bentrok dengan data dari run sebelumnya
    // (pengujian integrasi memakai database SQLite nyata di perangkat).
    final uniqueTitle =
        'Catatan integrasi ${DateTime.now().millisecondsSinceEpoch}';

    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Tambah catatan'), findsOneWidget);

    // 1. Tambah catatan lewat dialog.
    await tester.tap(find.text('Tambah catatan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Judul'),
      uniqueTitle,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Isi catatan'),
      'Dibuat oleh pengujian integrasi Week 12.',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    // 2. Catatan baru tampil di daftar.
    expect(find.text(uniqueTitle), findsOneWidget);

    // 3. Pencarian menemukan catatan tersebut.
    await tester.enterText(
      find.byKey(const Key('notes-search-field')),
      uniqueTitle,
    );
    await tester.pumpAndSettle();
    expect(find.text(uniqueTitle), findsOneWidget);

    // 4. Hapus pencarian mengembalikan daftar penuh.
    await tester.tap(find.byTooltip('Hapus pencarian').first);
    await tester.pumpAndSettle();

    // 5. Toggle mode offline mengubah status di kartu.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('Mode offline aktif'), findsOneWidget);
  });
}
