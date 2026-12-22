import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/customer_model.dart';
import '../models/debt_model.dart';

class LocalDbService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'buku_warung_offline.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE customers (
            id TEXT PRIMARY KEY,
            name TEXT,
            phone TEXT,
            address TEXT,
            createdAt TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE debts (
            id TEXT PRIMARY KEY,
            customerId TEXT,
            customerName TEXT,
            itemsNote TEXT,
            totalAmount REAL,
            paidAmount REAL,
            dueDate TEXT,
            status TEXT
          )
        ''');
      },
    );
  }

  Future<void> cacheCustomers(List<CustomerModel> list) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('customers');
    for (final item in list) {
      batch.insert('customers', item.toSqlite(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<CustomerModel>> getCachedCustomers() async {
    final db = await database;
    final maps = await db.query('customers', orderBy: 'name ASC');
    return maps.map((e) => CustomerModel.fromSqlite(e)).toList();
  }

  Future<void> cacheDebts(List<DebtModel> list) async {
    final db = await database;
    final batch = db.batch();
    batch.delete('debts');
    for (final item in list) {
      batch.insert('debts', item.toSqlite(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<DebtModel>> getCachedDebts() async {
    final db = await database;
    final maps = await db.query('debts', orderBy: 'dueDate ASC');
    return maps.map((e) => DebtModel.fromSqlite(e)).toList();
  }
}