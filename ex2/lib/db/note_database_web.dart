import 'dart:convert';
import 'dart:html' as html;

class NoteDatabase {
  static const _storageKey = 'notes_app_notes';
  static const _idKey = 'notes_app_last_id';

  static Future<int> _nextId() async {
    final s = html.window.localStorage[_idKey];
    final last = s == null ? 0 : int.tryParse(s) ?? 0;
    final next = last + 1;
    html.window.localStorage[_idKey] = next.toString();
    return next;
  }

  static Future<List<Map<String, dynamic>>> _readAll() async {
    final raw = html.window.localStorage[_storageKey];
    if (raw == null) return [];
    final decoded = json.decode(raw) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> _writeAll(List<Map<String, dynamic>> notes) async {
    html.window.localStorage[_storageKey] = json.encode(notes);
  }

  static Future<int> insertNote(Map<String, dynamic> note) async {
    final notes = await _readAll();
    final id = await _nextId();
    final n = Map<String, dynamic>.from(note);
    n['id'] = id;
    notes.add(n);
    await _writeAll(notes);
    return id;
  }

  static Future<List<Map<String, dynamic>>> getAllNotes() async {
    final notes = await _readAll();
    notes.sort((a, b) => (b['createdAt'] ?? '').toString().compareTo((a['createdAt'] ?? '').toString()));
    return notes;
  }

  static Future<void> updateNote(Map<String, dynamic> note) async {
    final notes = await _readAll();
    final idx = notes.indexWhere((n) => n['id'] == note['id']);
    if (idx != -1) {
      notes[idx] = Map<String, dynamic>.from(note);
      await _writeAll(notes);
    }
  }

  static Future<void> deleteNote(int id) async {
    final notes = await _readAll();
    notes.removeWhere((n) => n['id'] == id);
    await _writeAll(notes);
  }
}
