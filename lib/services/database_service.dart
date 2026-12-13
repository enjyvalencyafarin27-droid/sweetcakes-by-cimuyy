
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/order_record.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      p.join(dbPath, 'sweetcakes_order.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            customer TEXT NOT NULL,
            phone TEXT NOT NULL,
            address TEXT NOT NULL,
            payment TEXT NOT NULL,
            items TEXT NOT NULL,
            total REAL NOT NULL,
            status TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<int> insertOrder(OrderRecord order) async {
    final db = await database;
    return db.insert('orders', order.toMap());
  }

  Future<List<OrderRecord>> getOrders() async {
    final db = await database;
    final rows = await db.query('orders', orderBy: 'id DESC');
    return rows.map((row) => OrderRecord.fromMap(row)).toList();
  }

  Future<int> updateOrderStatus(int id, String status) async {
    final db = await database;
    return db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteOrder(int id) async {
    final db = await database;
    return db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
