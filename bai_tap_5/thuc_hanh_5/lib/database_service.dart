import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'user_model.dart';

class DatabaseService {
  // Áp dụng Singleton pattern
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  // Khởi tạo CSDL users.db và bảng Users
  Future<Database> initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'users.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE Users (
            id TEXT PRIMARY KEY,
            name TEXT,
            email TEXT,
            age INTEGER
          )
        ''');
      },
    );
  }

  // Thêm người dùng mới (Create)
  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert(
      'Users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Lấy danh sách người dùng
  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final List maps = await db.query('Users');
    return maps.map((map) => UserModel.fromJson(map)).toList();
  }

  // Cập nhật thông tin người dùng
  Future<int> editUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'Users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // Xóa người dùng (Delete)
  Future<int> deleteUser(String id) async {
    final db = await database;
    return await db.delete(
      'Users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}