import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';

class DatabaseService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'movies.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE movies (
            imdbID TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            year TEXT,
            poster TEXT,
            type TEXT,
            addedByUser INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  /// Insère ou remplace un film
  static Future<void> saveMovie(Movie movie, {bool addedByUser = false}) async {
    final db = await database;
    await db.insert(
      'movies',
      {
        'imdbID': movie.imdbId,
        'title': movie.title,
        'year': movie.year,
        'poster': movie.poster,
        'type': movie.type,
        'addedByUser': addedByUser ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Récupère tous les films du catalogue
  static Future<List<Movie>> getAllMovies() async {
    final db = await database;
    final rows = await db.query('movies', orderBy: 'title ASC');
    return rows.map((row) => Movie(
      imdbId: row['imdbID'] as String,
      title: row['title'] as String,
      year: row['year'] as String? ?? '',
      poster: row['poster'] as String? ?? 'N/A',
      type: row['type'] as String? ?? 'movie',
    )).toList();
  }

  /// Supprime un film
  static Future<void> deleteMovie(String imdbID) async {
    final db = await database;
    await db.delete('movies', where: 'imdbID = ?', whereArgs: [imdbID]);
  }

  /// Vérifie si un film est déjà dans la base
  static Future<bool> movieExists(String imdbID) async {
    final db = await database;
    final result = await db.query(
      'movies',
      where: 'imdbID = ?',
      whereArgs: [imdbID],
    );
    return result.isNotEmpty;
  }
}