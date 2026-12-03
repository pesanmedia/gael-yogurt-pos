import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gael_yogurt.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Tabel Kategori Rasa
    await db.execute('''
      CREATE TABLE rasa (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_rasa TEXT NOT NULL
      )
    ''');

    // 2. Tabel Kategori Ukuran & Harga
    await db.execute('''
      CREATE TABLE ukuran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_ukuran TEXT NOT NULL,
        harga INTEGER NOT NULL
      )
    ''');

    // 3. Tabel Transaksi / Pesanan
    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pemesan TEXT NOT NULL,
        rasa TEXT NOT NULL,
        ukuran TEXT NOT NULL,
        harga_satuan INTEGER NOT NULL,
        jumlah INTEGER NOT NULL,
        total_harga INTEGER NOT NULL,
        tanggal TEXT NOT NULL
      )
    ''');

    // Isi Data Awal Sesuai Brosur Gael Yogurt
    List<String> daftarRasa = [
      'Plain', 'Madu', 'Blueberry', 'Strawberry',
      'Peach', 'Mangga', 'Kiwi', 'Leci'
    ];
    for (var r in daftarRasa) {
      await db.insert('rasa', {'nama_rasa': r});
    }

    List<Map<String, dynamic>> daftarUkuran = [
      {'nama_ukuran': '250 ml', 'harga': 12500},
      {'nama_ukuran': '500 ml', 'harga': 24000},
      {'nama_ukuran': '1 liter', 'harga': 45000},
    ];
    for (var u in daftarUkuran) {
      await db.insert('ukuran', u);
    }
  }

  // --- CRUD RASA ---
  Future<List<Map<String, dynamic>>> getRasa() async {
    final db = await instance.database;
    return await db.query('rasa');
  }

  Future<int> insertRasa(String namaRasa) async {
    final db = await instance.database;
    return await db.insert('rasa', {'nama_rasa': namaRasa});
  }

  // --- CRUD UKURAN ---
  Future<List<Map<String, dynamic>>> getUkuran() async {
    final db = await instance.database;
    return await db.query('ukuran');
  }

  Future<int> insertUkuran(String namaUkuran, int harga) async {
    final db = await instance.database;
    return await db.insert('ukuran', {'nama_ukuran': namaUkuran, 'harga': harga});
  }

  // --- CRUD PESANAN ---
  Future<int> insertPesanan(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('pesanan', row);
  }

  Future<List<Map<String, dynamic>>> getPesanan() async {
    final db = await instance.database;
    return await db.query('pesanan', orderBy: 'id DESC');
  }

  Future<int> deletePesanan(int id) async {
    final db = await instance.database;
    return await db.delete('pesanan', where: 'id = ?', whereArgs: [id]);
  }
}
