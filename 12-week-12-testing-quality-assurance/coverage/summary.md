# Ringkasan Cakupan Pengujian

Dihasilkan dari `flutter test --coverage` (file lengkap: [`lcov.info`](lcov.info)).

**Total: 731 / 827 baris (88.4%)**

| File | Baris diuji | Total baris | Cakupan |
|---|---:|---:|---:|
| `lib\app\providers.dart` | 3 | 3 | 100% |
| `lib\core\failures.dart` | 4 | 6 | 66.7% |
| `lib\core\format.dart` | 3 | 3 | 100% |
| `lib\core\rebuild_stats.dart` | 10 | 10 | 100% |
| `lib\features\assistant\data\repositories\gemini_assistant_repository.dart` | 40 | 40 | 100% |
| `lib\features\assistant\domain\entities\chat_message.dart` | 1 | 1 | 100% |
| `lib\features\assistant\domain\usecases\ask_assistant.dart` | 5 | 5 | 100% |
| `lib\features\assistant\presentation\pages\chat_page.dart` | 54 | 57 | 94.7% |
| `lib\features\assistant\presentation\providers\assistant_providers.dart` | 33 | 38 | 86.8% |
| `lib\features\assistant\presentation\widgets\message_bubble.dart` | 13 | 13 | 100% |
| `lib\features\notes\data\models\note_model.dart` | 21 | 21 | 100% |
| `lib\features\notes\data\repositories\note_repository_impl.dart` | 39 | 45 | 86.7% |
| `lib\features\notes\domain\entities\note.dart` | 1 | 1 | 100% |
| `lib\features\notes\domain\usecases\add_note.dart` | 6 | 6 | 100% |
| `lib\features\notes\domain\usecases\get_notes.dart` | 3 | 3 | 100% |
| `lib\features\notes\domain\usecases\search_notes.dart` | 6 | 6 | 100% |
| `lib\features\notes\domain\usecases\sync_notes.dart` | 13 | 14 | 92.9% |
| `lib\features\notes\domain\usecases\update_note.dart` | 6 | 6 | 100% |
| `lib\features\notes\presentation\pages\note_detail_page.dart` | 21 | 27 | 77.8% |
| `lib\features\notes\presentation\pages\notes_page.dart` | 129 | 144 | 89.6% |
| `lib\features\notes\presentation\providers\notes_actions.dart` | 8 | 8 | 100% |
| `lib\features\notes\presentation\providers\notes_providers.dart` | 36 | 42 | 85.7% |
| `lib\features\notes\presentation\widgets\note_tile.dart` | 21 | 21 | 100% |
| `lib\features\notes\presentation\widgets\notes_search_field.dart` | 22 | 24 | 91.7% |
| `lib\features\notes\presentation\widgets\offline_card.dart` | 34 | 42 | 81% |
| `lib\features\posts\data\models\post_model.dart` | 7 | 7 | 100% |
| `lib\features\posts\data\repositories\post_repository_impl.dart` | 33 | 38 | 86.8% |
| `lib\features\posts\domain\entities\post.dart` | 1 | 1 | 100% |
| `lib\features\posts\domain\usecases\load_posts.dart` | 4 | 4 | 100% |
| `lib\features\posts\domain\usecases\refresh_posts.dart` | 6 | 6 | 100% |
| `lib\features\posts\presentation\providers\posts_providers.dart` | 32 | 37 | 86.5% |
| `lib\features\posts\presentation\widgets\posts_section.dart` | 25 | 27 | 92.6% |
| `lib\features\settings\data\repositories\prefs_repository_impl.dart` | 18 | 24 | 75% |
| `lib\features\settings\presentation\pages\settings_page.dart` | 39 | 41 | 95.1% |
| `lib\features\settings\presentation\providers\settings_providers.dart` | 15 | 17 | 88.2% |
| `lib\infrastructure\database\database_factory_io.dart` | 0 | 4 | 0% |
| `lib\infrastructure\database\db.dart` | 0 | 8 | 0% |
| `lib\main.dart` | 10 | 14 | 71.4% |
| `lib\routes.dart` | 9 | 13 | 69.2% |

Catatan: `lib/infrastructure/database/db.dart` dan `database_factory_io.dart` 0% karena bergantung pada platform/perangkat; jalur ini dicakup pengujian integrasi di device (lihat README) dan repository SQLite diuji terpisah dengan database in-memory.
