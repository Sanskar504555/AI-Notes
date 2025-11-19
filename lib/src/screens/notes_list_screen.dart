import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/note_card.dart';
import '../providers/notes_provider.dart';
import '../providers/search_provider.dart';

class NotesListScreen extends ConsumerWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredNotesAsync = ref.watch(filteredNotesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI Notes',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,

        actions: [
          IconButton(
            icon: const Icon(Icons.smart_toy_outlined, color: Colors.deepPurple),
            tooltip: "AI Assistant",
            onPressed: () => Navigator.pushNamed(context, '/ai'),
          ),
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF9F9FB),
              Color(0xFFEAEAFF),
            ],
          ),
        ),

        child: Column(
          children: [

            // 🔍 Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search notes...",
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) =>
                ref.read(searchQueryProvider.notifier).state = val,
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: filteredNotesAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.deepPurple),
                ),

                error: (err, st) => Center(
                  child: Text(
                    "Error loading notes:\n$err",
                    textAlign: TextAlign.center,
                  ),
                ),

                data: (notes) {
                  if (notes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/empty_notes.png',
                            width: 260,
                            opacity: const AlwaysStoppedAnimation(0.9),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No notes found.',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: NoteCard(
                          note: note,
                          onTap: () async {
                            await Navigator.pushNamed(
                              context,
                              '/editor',
                              arguments: note,
                            );

                            await ref.read(notesProvider.notifier).refresh();
                          },
                          onDelete: () async {
                            await ref
                                .read(notesProvider.notifier)
                                .delete(note.id);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Note deleted')),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/editor');
          await ref.read(notesProvider.notifier).refresh();
        },
        backgroundColor: const Color(0xFF4F46E5),
        child: const Icon(Icons.add),
      ),
    );
  }
}