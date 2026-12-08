import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_ai_notes/features/posts/presentation/providers/posts_providers.dart';

/// Pengujian unit state pagination tanpa widget.
///
/// Memakai [ProviderContainer] agar notifier diuji langsung: menambah
/// halaman, berhenti di total, dan tidak pernah melebihi jumlah data.
void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  test('nilai awal satu halaman (10 bacaan)', () {
    expect(container.read(postsPaginationProvider), 10);
    expect(PostsPaginationNotifier.pageSize, 10);
  });

  test('loadMore menambah 10 per halaman', () {
    final notifier = container.read(postsPaginationProvider.notifier);
    notifier.loadMore(25);
    expect(container.read(postsPaginationProvider), 20);
    notifier.loadMore(25);
    expect(container.read(postsPaginationProvider), 25);
  });

  test('loadMore berhenti di total dan tidak melebihi jumlah data', () {
    final notifier = container.read(postsPaginationProvider.notifier);
    notifier.loadMore(25);
    notifier.loadMore(25);
    notifier.loadMore(25);
    expect(container.read(postsPaginationProvider), 25);
  });

  test('loadMore tidak berubah bila total lebih kecil dari halaman', () {
    final notifier = container.read(postsPaginationProvider.notifier);
    notifier.loadMore(5);
    expect(container.read(postsPaginationProvider), 10);
  });
}
