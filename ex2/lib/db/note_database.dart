// Conditional export: use the native sqflite implementation on
// mobile/desktop and a localStorage-based fallback on the web.
export 'note_database_io.dart' if (dart.library.html) 'note_database_web.dart';
