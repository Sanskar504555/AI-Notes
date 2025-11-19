import '../models/note.dart';

class InMemoryNotesRepo {
  final List<Note> _notes = [];

  List<Note> getAll() {
    return List.unmodifiable(_notes);
  }

  Note create(String title, String body) {
    final note = Note(
      id: DateTime.now().toIso8601String(),
      title: title,
      body: body,
    );
    _notes.insert(0, note);
    return note;
  }

  void update(Note updated) {
    final idx = _notes.indexWhere((n) => n.id == updated.id);
    if (idx == -1) return;
    updated.updatedAt = DateTime.now();
    _notes[idx] = updated;
  }

  void delete(String id) {
    _notes.removeWhere((n) => n.id == id);
  }
}
