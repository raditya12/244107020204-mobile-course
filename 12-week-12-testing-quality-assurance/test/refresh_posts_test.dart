import 'package:flutter_test/flutter_test.dart';
import 'package:week12_ai_notes/core/failures.dart';
import 'package:week12_ai_notes/features/posts/domain/entities/post.dart';
import 'package:week12_ai_notes/features/posts/domain/usecases/refresh_posts.dart';

import 'helpers/fakes.dart';

/// Pengujian unit use case refresh bacaan: sukses menyimpan cache,
/// kegagalan diteruskan, dan pembatalan saat tidak boleh refresh.
void main() {
  final remotePosts = [
    const Post(id: 1, title: 'Bacaan satu', body: 'Isi satu.'),
    const Post(id: 2, title: 'Bacaan dua', body: 'Isi dua.'),
  ];

  test('sukses mengambil API lalu menyimpan ke cache', () async {
    final repo = FakePostRepository(remote: remotePosts);
    final result = await RefreshPosts(repo).call(canRefresh: () => true);

    expect(result.failure, isNull);
    expect(result.posts, hasLength(2));
    expect(repo.saved, hasLength(2));
    expect(repo.remoteRequests, 1);
  });

  test('kegagalan jaringan diteruskan tanpa menyimpan cache', () async {
    final repo = FakePostRepository(
      remoteFailure: const NetworkFailure('offline'),
    );
    final result = await RefreshPosts(repo).call(canRefresh: () => true);

    expect(result.posts, isNull);
    expect(result.failure, isA<NetworkFailure>());
    expect(repo.saved, isNull);
  });

  test('tidak memanggil API saat canRefresh bernilai false', () async {
    final repo = FakePostRepository(remote: remotePosts);
    final result = await RefreshPosts(repo).call(canRefresh: () => false);

    expect(result.posts, isNull);
    expect(result.failure, isNull);
    expect(repo.remoteRequests, 0);
  });
}
