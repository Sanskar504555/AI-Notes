import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../services/backend_ai_service.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final Note? note;
  const NoteEditorScreen({super.key, this.note});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen>
    with TickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  bool _isLoading = false;

  final List<String> _aiResponses = [];

  final ScrollController _aiScroll = ScrollController();
  final ScrollController _editorScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.body;
    }
  }

  @override
  void dispose() {
    _aiScroll.dispose();
    _editorScroll.dispose();
    super.dispose();
  }

  Future<void> _runAI(String action) async {
    final text = _contentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final api = BackendAIService();
      final result = await api.sendAction(action, text);

      _aiResponses.add("");
      final index = _aiResponses.length - 1;
      // simple typing effect
      for (int i = 0; i <= result.length; i++) {
        await Future.delayed(const Duration(milliseconds: 8));
        setState(() => _aiResponses[index] = result.substring(0, i));
      }

      await Future.delayed(const Duration(milliseconds: 50));
      _aiScroll.animateTo(
        _aiScroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("AI Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim().isEmpty
        ? 'Untitled Note'
        : _titleController.text.trim();

    final body = _contentController.text;

    if (widget.note == null) {
      await ref.read(notesProvider.notifier).create(title, body);
    } else {
      final updated = widget.note!.copyWith(title: title, body: body, updatedAt: DateTime.now());
      // call renamed method according to your provider
      await ref.read(notesProvider.notifier).updateNote(updated);
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _saveAIResponseAsNote(int index) async {
    final aiText = _aiResponses[index];
    if (aiText.trim().isEmpty) return;

    await ref.read(notesProvider.notifier).create('AI result', aiText);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved AI result as note')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(widget.note == null ? 'New Note' : 'Edit Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.deepPurple),
            onPressed: _saveNote,
            tooltip: 'Save note',
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          if (wide) {
            // two column layout
            return Row(
              children: [
                // Editor column
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _editorCard(),
                  ),
                ),

                // vertical divider
                const VerticalDivider(width: 1),

                // AI panel
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _aiPanel(),
                  ),
                ),
              ],
            );
          } else {
            return SingleChildScrollView(
              child: Column(
                children: [
                  Padding(padding: const EdgeInsets.all(16), child: _editorCard()),
                  const Divider(),
                  Padding(padding: const EdgeInsets.all(16), child: _aiPanel()),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _editorCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Note title...',
            ),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: _contentController,
              maxLines: null,
              scrollController: _editorScroll,
              decoration: const InputDecoration(
                hintText: 'Write your note...',
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiPanel() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8F7FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              const Text('Gemini Assistant', style: TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              DropdownButton<String>(
                value: 'Summarize',
                items: const [
                  DropdownMenuItem(value: 'Summarize', child: Text('Summarize')),
                  DropdownMenuItem(value: 'Expand', child: Text('Expand')),
                  DropdownMenuItem(value: 'Improve', child: Text('Improve')),
                ],
                onChanged: (v) async {
                  if (v != null) await _runAI(v);
                },
              ),
            ],
          ),

          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              controller: _aiScroll,
              itemCount: _aiResponses.length,
              itemBuilder: (context, index) {
                final ai = _aiResponses[index];
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(ai),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.save_outlined, color: Colors.green),
                          tooltip: 'Save as note',
                          onPressed: () => _saveAIResponseAsNote(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy, color: Colors.grey),
                          tooltip: 'Copy',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: ai));
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied')));
                          },
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),


          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _runAI('Summarize'),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Summarize'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _runAI('Expand'),
                  icon: const Icon(Icons.open_in_full),
                  label: const Text('Expand'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : () => _runAI('Improve'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Improve'),
                ),
              ),
            ],
          ),

          if (_isLoading) const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: LinearProgressIndicator(color: Colors.deepPurple),
          ),
        ],
      ),
    );
  }
}