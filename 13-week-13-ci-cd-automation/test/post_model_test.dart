import 'package:flutter_test/flutter_test.dart';
import 'package:week13_ai_notes/features/posts/data/models/post_model.dart';

/// Pengujian unit model bacaan: mapping JSON/SQLite dan konversi ke entity.
void main() {
  test('fromMap membaca id, judul, dan isi', () {
    final model = PostModel.fromMap({
      'id': 3,
      'title': 'Judul bacaan',
      'body': 'Isi bacaan.',
    });
    expect(model.id, 3);
    expect(model.title, 'Judul bacaan');
    expect(model.body, 'Isi bacaan.');
  });

  test('fromMap menerima angka bertipe double dari JSON', () {
    // JSON hasil decode bisa memberi num (double); model harus aman.
    final model = PostModel.fromMap({
      'id': 5.0,
      'title': 'Judul',
      'body': 'Isi',
    });
    expect(model.id, 5);
  });

  test('toMap dan fromMap bolak-balik konsisten', () {
    const original = PostModel(id: 9, title: 'A', body: 'B');
    final roundTrip = PostModel.fromMap(original.toMap());
    expect(roundTrip.id, 9);
    expect(roundTrip.title, 'A');
    expect(roundTrip.body, 'B');
  });

  test('toEntity menghasilkan entity murni dengan nilai sama', () {
    const model = PostModel(id: 2, title: 'T', body: 'B');
    final entity = model.toEntity();
    expect(entity.id, 2);
    expect(entity.title, 'T');
    expect(entity.body, 'B');
  });

  test('fromMap gagal jelas bila field wajib hilang', () {
    expect(
      () => PostModel.fromMap({'id': 1, 'title': 'Tanpa isi'}),
      throwsA(isA<TypeError>()),
    );
  });
}
