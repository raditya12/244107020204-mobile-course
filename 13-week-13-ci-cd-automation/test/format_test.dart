import 'package:flutter_test/flutter_test.dart';
import 'package:week13_ai_notes/core/format.dart';

/// Pengujian unit fungsi murni di `lib/core/format.dart`.
///
/// Arrange-Act-Assert sederhana: tidak ada widget, tidak ada I/O.
void main() {
  group('formatTimestamp', () {
    test('membuang komponen mikrodetik', () {
      final value = DateTime(2026, 11, 9, 14, 30, 5, 123, 456);
      expect(formatTimestamp(value), '2026-11-09 14:30:05');
    });

    test('mempertahankan tanggal dan jam lokal', () {
      final value = DateTime(2026, 1, 2, 3, 4, 5);
      expect(formatTimestamp(value), '2026-01-02 03:04:05');
    });
  });

  group('parseNoteId', () {
    test('mengembalikan integer untuk id valid', () {
      expect(parseNoteId('12'), 12);
    });

    test('mengembalikan null untuk id bukan angka', () {
      expect(parseNoteId('abc'), isNull);
    });

    test('mengembalikan null untuk string kosong atau null', () {
      expect(parseNoteId(''), isNull);
      expect(parseNoteId(null), isNull);
    });

    test('kasus tepi: spasi di sekitar angka tetap diterima int.tryParse', () {
      // Dokumentasi Dart: int.parse mengizinkan whitespace di awal/akhir.
      expect(parseNoteId(' 7 '), 7);
    });
  });
}
