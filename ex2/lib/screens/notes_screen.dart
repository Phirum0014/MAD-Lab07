import 'package:flutter/material.dart';
import '../db/note_database.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  // Re-assigned on every mutation to re-trigger FutureBuilder
  late Future<List<Map<String, dynamic>>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  // Reassigning the Future is what causes FutureBuilder to rebuild
  void _refresh() {
    setState(() {
      _notesFuture = NoteDatabase.getAllNotes();
    });
  }

  // ── Bottom sheet: create or edit ───────────────────────────────────────
  void _openBottomSheet({Map<String, dynamic>? existing}) {
    final titleCtrl =
        TextEditingController(text: existing?['title'] ?? '');
    final bodyCtrl =
        TextEditingController(text: existing?['body'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // lets sheet resize for keyboard
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              existing == null ? 'New Note' : 'Edit Note',
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bodyCtrl,
              decoration: const InputDecoration(
                labelText: 'Body',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final now = DateTime.now().toIso8601String();

                  if (existing == null) {
                    // INSERT new note
                    await NoteDatabase.insertNote({
                      'title':     titleCtrl.text.trim(),
                      'body':      bodyCtrl.text.trim(),
                      'createdAt': now,
                    });
                  } else {
                    // UPDATE existing note (keep original createdAt)
                    await NoteDatabase.updateNote({
                      'id':        existing['id'],
                      'title':     titleCtrl.text.trim(),
                      'body':      bodyCtrl.text.trim(),
                      'createdAt': existing['createdAt'],
                    });
                  }

                  if (ctx.mounted) Navigator.pop(ctx);
                  _refresh(); // re-trigger FutureBuilder
                },
                child: Text(existing == null ? 'Save' : 'Update'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Long-press dialog: Edit / Delete ───────────────────────────────────
  void _showOptions(Map<String, dynamic> note) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note['title']),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _openBottomSheet(existing: note);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () async {
              await NoteDatabase.deleteNote(note['id'] as int);
              if (mounted) Navigator.pop(context);
              _refresh();
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // TODO 6 — FutureBuilder list + FAB + long-press options
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openBottomSheet(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final notes = snapshot.data ?? [];

          if (notes.isEmpty) {
            return const Center(
              child: Text('No notes yet. Tap + to add one.'),
            );
          }

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (_, i) {
              final note = notes[i];
              return ListTile(
                title: Text(note['title']),
                subtitle: Text(
                  note['body'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Text(
                  note['createdAt'].toString().substring(0, 10),
                  style: const TextStyle(
                      fontSize: 11, color: Colors.grey),
                ),
                onLongPress: () => _showOptions(note),
              );
            },
          );
        },
      ),
    );
  }
}
