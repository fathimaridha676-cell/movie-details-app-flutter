import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqlite_api.dart';

class SqlManager {
  late Database db;
  Future<void> initialize() async {
    String path = await getDatabasesPath();
    path = '$path/moviedb.db';
    db = await openDatabase(
      path,
      version: 4,
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE USERS(id integer primary key , name text, email text, password text,phone text)",
        );
        await db.execute(
          "CREATE TABLE MyList(id text ,user integer references USERS(id),primary key(id,user))",
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // await db.execute(
        //   "ALTER TABLE MyList modify column id text primary key",
        // );

        await db.execute("DROP TABLE MyList");
        await db.execute(
          "CREATE TABLE MyList(id text ,user integer references USERS(id),primary key(id,user))",
        );
      },
    );
  }

  Future<int> insertUser({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    int id = await db.transaction((trx) async {
      int id = await trx.insert('USERS', {
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
      });
      return id;
    });
    return id;
  }

  Future<Map?> getUserByEmail(String email) async {
    List<Map> user = await db.query(
      'USERS',
      where: 'email=?',
      whereArgs: [email],
    );
    if (user.isNotEmpty) return user.first;
    return null;
  }

  Future<Map?> getUserById(int id) async {
    List<Map> user = await db.query('USERS', where: 'id=?', whereArgs: [id]);
    if (user.isNotEmpty) return user.first;
    return null;
  }

  Future<void> insertMovie(String movieId, int userId) async {
    await db.transaction((trx) async {
      await trx.insert('MyList', {'id': movieId, 'user': userId});
    });
  }

  Future<List<Map>> getMoviesFromList(int id) async {
    List<Map> movies = await db.query(
      'MyList',
      where: 'user = ?',
      whereArgs: [id],
    );

    return movies;
  }

  Future<void> deleteMovie(String id) async {
    await db.delete('MyList', where: 'id=?', whereArgs: [id]);
  }
}

SqlManager database = SqlManager();
var secureStore = FlutterSecureStorage();
