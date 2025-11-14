import '../../models/note.dart';
import '../../services/database.service.dart';

class NoteDao {
  
  final dbHelper = DatabaseHelper();

  Future<int> insertNote(Note note) async {
    final db = await dbHelper.database;
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getNotesByUser(int userId) async {
    final db = await dbHelper.database;
    final List<Map<String, dynamic>> maps =
        await db.query('notes', where: 'user_id = ?', whereArgs: [userId]);
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  Future<int> updateNote(Note note) async {
    final db = await dbHelper.database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await dbHelper.database;
    return await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
