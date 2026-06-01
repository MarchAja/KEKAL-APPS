import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Helper database SQLite lokal (offline) untuk KEKAL APPS.
class DB {
  DB._();
  static final DB instance = DB._();
  static Database? _db;

  Future<String> get path async => join(await getDatabasesPath(), 'kekal.db');

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    return openDatabase(
      await path,
      version: 3,
      onCreate: (db, _) async => _createAll(db),
      onUpgrade: (db, oldV, _) async {
        if (oldV < 2) {
          await db.execute('ALTER TABLE jemaat ADD COLUMN tanggal_lahir TEXT');
          await db.execute(_pengeluaranSql);
        }
        if (oldV < 3) {
          await db.execute('ALTER TABLE persembahan ADD COLUMN kategori TEXT');
        }
      },
    );
  }

  static const _pengeluaranSql = '''
    CREATE TABLE pengeluaran(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tanggal TEXT NOT NULL,
      jumlah REAL NOT NULL,
      keterangan TEXT)''';

  Future<void> _createAll(Database db) async {
    await db.execute('''
      CREATE TABLE jemaat(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        alamat TEXT,
        telepon TEXT,
        tanggal_lahir TEXT)''');
    await db.execute('''
      CREATE TABLE persembahan(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        jumlah REAL NOT NULL,
        keterangan TEXT,
        kategori TEXT)''');
    await db.execute('''
      CREATE TABLE perpuluhan(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        jumlah REAL NOT NULL,
        tanggal TEXT NOT NULL)''');
    await db.execute(_pengeluaranSql);
  }

  Future<List<Map<String, dynamic>>> getAll(String table,
      {String orderBy = 'id DESC',
      String? where,
      List<Object?>? whereArgs}) async {
    final db = await database;
    return db.query(table, orderBy: orderBy, where: where, whereArgs: whereArgs);
  }

  Future<void> insert(String table, Map<String, dynamic> row) async {
    final db = await database;
    await db.insert(table, row);
  }

  Future<void> update(String table, int id, Map<String, dynamic> row) async {
    final db = await database;
    await db.update(table, row, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(String table, int id) async {
    final db = await database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<double> total(String table,
      {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    final r = await db.rawQuery(
        'SELECT COALESCE(SUM(jumlah),0) AS t FROM $table'
        '${where != null ? ' WHERE $where' : ''}',
        whereArgs);
    return (r.first['t'] as num).toDouble();
  }

  Future<int> count(String table) async {
    final db = await database;
    return Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM $table')) ??
        0;
  }

  /// Total jumlah dikelompokkan per nama (untuk rekap perpuluhan per jemaat).
  Future<List<Map<String, dynamic>>> rekapPerNama(String table) async {
    final db = await database;
    return db.rawQuery('SELECT nama, SUM(jumlah) AS total, COUNT(*) AS jml '
        'FROM $table GROUP BY nama ORDER BY total DESC');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
