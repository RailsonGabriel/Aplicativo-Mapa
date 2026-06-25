import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contato.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('agenda_ifpi.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 3, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    // Criação da tabela de contatos
    await db.execute('''
      CREATE TABLE contatos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        email TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL
      )
    ''');

    // Criação da tabela de usuários
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        senha TEXT NOT NULL
      )
    ''');

    // Usuário padrão inserido inicialmente para facilitar seus testes
    await db.insert('usuarios', {
      'email': 'aluno@ifpi.edu.br',
      'senha': '123456',
    });
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS contatos');
      await db.execute('DROP TABLE IF EXISTS usuarios');
      await _createDB(db, newVersion);
    }
  }

  // --- MÉTODOS DE USUÁRIOS ---
  Future<int> cadastrarUsuario(String email, String senha) async {
    final db = await instance.database;
    return await db.insert('usuarios', {
      'email': email,
      'senha': senha,
    });
  }

  Future<bool> verificarLogin(String email, String senha) async {
    final db = await instance.database;
    final result = await db.query(
      'usuarios',
      where: 'email = ? AND senha = ?',
      whereArgs: [email, senha],
    );
    return result.isNotEmpty;
  }

  // --- MÉTODOS DE CONTATOS ---
  Future<int> insertContato(Contato contato) async {
    final db = await instance.database;
    return await db.insert('contatos', contato.toMap());
  }

  Future<List<Contato>> queryAllContatos() async {
    final db = await instance.database;
    final result = await db.query('contatos', orderBy: 'nome ASC');
    return result.map((json) => Contato.fromMap(json)).toList();
  }

  Future<int> updateContato(Contato contato) async {
    final db = await instance.database;
    return await db.update(
      'contatos',
      contato.toMap(),
      where: 'id = ?',
      whereArgs: [contato.id],
    );
  }

  Future<int> deleteContato(int id) async {
    final db = await instance.database;
    return await db.delete(
      'contatos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}