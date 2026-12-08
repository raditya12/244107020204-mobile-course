import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_ai_notes/app/providers.dart';
import 'package:week12_ai_notes/features/notes/domain/entities/note.dart';
import 'package:week12_ai_notes/features/notes/domain/usecases/sync_notes.dart';
import 'package:week12_ai_notes/features/notes/presentation/providers/notes_providers.dart';
import 'package:week12_ai_notes/features/settings/presentation/providers/settings_providers.dart';

import 'helpers/fakes.dart';

/// Pengujian notifier sinkronisasi lewat ProviderContainer:
/// sukses menandai tersinkron dan mode offline menolak antrean.
void main() {
  late FakeNoteRepository repo;
  late ProviderContainer container;

  Note dirtyNote(int id) => Note(
    id: id,
    title: 'Catatan $id',
    updatedAt: DateTime(2026, 11, 9, 8, id),
    dirty: true,
  );

  setUp(() {
    repo = FakeNoteRepository(seed: [dirtyNote(1), dirtyNote(2)]);
    container = ProviderContainer(
      overrides: [
        noteRepositoryProvider.overrideWithValue(repo),
        prefsRepositoryProvider.overrideWithValue(FakePrefsRepository()),
        // Upload tanpa delay agar test cepat.
        syncNotesProvider.overrideWithValue(
          SyncNotes(repo, upload: () async {}),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  test('synchronize mengirim antrean dan menandai tersinkron', () async {
    await container.read(syncProvider.notifier).synchronize();

    expect(container.read(syncProvider).value, 2);
    expect((await repo.countDirty()).count, 0);
    expect(repo.syncedTitles, hasLength(2));
  });

  test('mode offline menolak sinkronisasi dan antrean tetap ada', () async {
    container.read(forceOfflineProvider.notifier).setOffline(true);

    await container.read(syncProvider.notifier).synchronize();

    final state = container.read(syncProvider);
    expect(state.hasError, isTrue);
    expect('${state.error}', contains('Mode offline aktif'));
    expect((await repo.countDirty()).count, 2);
    expect(repo.syncedTitles, isEmpty);
  });
}
