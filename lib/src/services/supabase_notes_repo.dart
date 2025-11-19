import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';

class SupabaseNotesRepo {
  final supabase = Supabase.instance.client;

  Future<List<Note>> getAll() async {
    final user = supabase.auth.currentUser;
    if (user == null) return [];

    final response = await supabase
        .from('notes')
        .select()
        .eq('user_id', user.id)
        .order('updated_at', ascending: false);

    return response.map((row) => Note(
      id: row['id'],
      title: row['title'],
      body: row['body'] ?? '',
      pinned: row['pinned'] ?? false,
      createdAt: DateTime.parse(row['created_at']),
      updatedAt: DateTime.parse(row['updated_at']),
    )).toList();
  }

  Future<Note> create(String title, String body) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception("User not logged in");

    final response = await supabase.from('notes').insert({
      'user_id': user.id,
      'title': title,
      'body': body,
      'pinned': false,
    }).select().single();

    return Note(
      id: response['id'],
      title: response['title'],
      body: response['body'] ?? '',
      pinned: response['pinned'] ?? false,
      createdAt: DateTime.parse(response['created_at']),
      updatedAt: DateTime.parse(response['updated_at']),
    );
  }

  Future<void> update(Note note) async {
    await supabase.from('notes').update({
      'title': note.title,
      'body': note.body,
      'pinned': note.pinned,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', note.id);
  }

  Future<void> delete(String id) async {
    await supabase.from('notes').delete().eq('id', id);
  }
}