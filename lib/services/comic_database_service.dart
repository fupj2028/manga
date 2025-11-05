import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/comic_book.dart';

class ComicDatabaseService {
  static const _dbName = 'comics.db';
  static const _dbVersion = 1;
  static const _table = 'comics';

  late Database _db;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, _dbName),
      version: _dbVersion,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE $_table('
          'id TEXT PRIMARY KEY,'
          'title TEXT,'
          'coverPath TEXT,'
          'rootPath TEXT,'
          'chapters TEXT,'
          'addedDate TEXT'
          ')',
        );
      },
    );
  }

  Future<void> insertComic(ComicBook comic) async {
    await _db.insert(
      _table,
      comic.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ComicBook>> getComics() async {
    final List<Map<String, dynamic>> maps = await _db.query(_table);
    return List.generate(maps.length, (i) => ComicBook.fromMap(maps[i]));
  }

  Future<void> deleteComic(String id) async {
    await _db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
  
  Future<void> close() async => _db.close();
}