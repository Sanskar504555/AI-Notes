import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'notes_provider.dart';
import '../models/note.dart';

final searchQueryProvider = StateProvider<String>((ref) => "");

final filteredNotesProvider = Provider<AsyncValue<List<Note>>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final notesAsync = ref.watch(notesProvider);

  return notesAsync.when(
    loading: () => const AsyncValue.loading(),
    error: (err, st) => AsyncValue.error(err, st),
    data: (notes) {
      if (query.isEmpty) {
        return AsyncValue.data(notes);
      }

      final filtered = notes.where((n) {
        final q = query.toLowerCase();
        return n.title.toLowerCase().contains(q) ||
            n.body.toLowerCase().contains(q);
      }).toList();

      return AsyncValue.data(filtered);
    },
  );
});