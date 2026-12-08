import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:week13_ai_notes/core/failures.dart';
import 'package:week13_ai_notes/features/posts/data/repositories/post_repository_impl.dart';
import 'package:week13_ai_notes/features/posts/domain/entities/post.dart';

/// Adapter Dio palsu: selalu gagal koneksi (deterministik, tanpa internet).
class _FailingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    throw DioException(
      requestOptions: options,
      type: DioExceptionType.connectionError,
      message: 'koneksi ditolak (simulasi)',
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Adapter Dio palsu: mengembalikan JSON statis.
class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.payload);

  final String payload;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      payload,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Pengujian repository bacaan: cache SQLite in-memory + Dio dengan adapter
/// palsu, sehingga tidak menyentuh jaringan nyata.
void main() {
  sqfliteFfiInit();
  late Database db;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute(
      'CREATE TABLE cached_posts(id INTEGER PRIMARY KEY, '
      'payload TEXT NOT NULL, cached_at TEXT NOT NULL)',
    );
  });

  tearDown(() => db.close());

  PostRepositoryImpl repositoryWith({HttpClientAdapter? adapter}) {
    final dio = Dio();
    if (adapter != null) dio.httpClientAdapter = adapter;
    return PostRepositoryImpl(openDb: () async => db, dio: dio);
  }

  test('cache kosong mengembalikan daftar kosong tanpa failure', () async {
    final result = await repositoryWith().readCachedPosts();
    expect(result.posts, isEmpty);
    expect(result.failure, isNull);
  });

  test(
    'saveCachedPosts lalu readCachedPosts mengembalikan data sama',
    () async {
      final repo = repositoryWith();
      final posts = [
        const Post(id: 1, title: 'Satu', body: 'Isi satu.'),
        const Post(id: 2, title: 'Dua', body: 'Isi dua.'),
      ];

      final saved = await repo.saveCachedPosts(posts);
      expect(saved.ok, isTrue);

      final cached = await repo.readCachedPosts();
      expect(cached.posts, hasLength(2));
      expect(cached.posts.first.title, 'Satu');
      expect(cached.posts.last.body, 'Isi dua.');
    },
  );

  test('saveCachedPosts menimpa cache lama (bukan menumpuk)', () async {
    final repo = repositoryWith();
    await repo.saveCachedPosts([
      const Post(id: 1, title: 'Lama', body: 'Lama.'),
    ]);
    await repo.saveCachedPosts([
      const Post(id: 2, title: 'Baru', body: 'Baru.'),
    ]);

    final cached = await repo.readCachedPosts();
    expect(cached.posts, hasLength(1));
    expect(cached.posts.single.id, 2);
  });

  test('fetchRemotePosts mem-parse JSON dari API', () async {
    final repo = repositoryWith(
      adapter: _JsonAdapter(
        '[{"id":1,"title":"Judul","body":"Isi"},'
        '{"id":2,"title":"Kedua","body":"Isi dua"}]',
      ),
    );

    final result = await repo.fetchRemotePosts();
    expect(result.failure, isNull);
    expect(result.posts, hasLength(2));
    expect(result.posts.first.title, 'Judul');
  });

  test(
    'fetchRemotePosts menerjemahkan kegagalan jaringan jadi failure',
    () async {
      final repo = repositoryWith(adapter: _FailingAdapter());

      final result = await repo.fetchRemotePosts();
      expect(result.posts, isEmpty);
      expect(result.failure, isA<NetworkFailure>());
    },
  );
}
