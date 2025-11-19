import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/note.dart';
import '../services/supabase_notes_repo.dart';

final notesRepoProvider = Provider((ref) => SupabaseNotesRepo());

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() async {
    final repo = ref.read(notesRepoProvider);
    return await repo.getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final repo = ref.read(notesRepoProvider);
    final notes = await repo.getAll();
    state = AsyncData(notes);
  }

  Future<void> create(String title, String body) async {
    final repo = ref.read(notesRepoProvider);
    final newNote = await repo.create(title, body);

    state = state.whenData((notes) => [newNote, ...notes]);
  }

  Future<void> updateNote(Note note) async {
    final repo = ref.read(notesRepoProvider);
    await repo.update(note);
    await refresh();
  }

  Future<void> delete(String id) async {
    final repo = ref.read(notesRepoProvider);
    await repo.delete(id);
    await refresh();
  }
}

final notesProvider =
AsyncNotifierProvider<NotesNotifier, List<Note>>(() => NotesNotifier());