import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';
import '../database/migrations/create_users_table.dart';
import '../database/migrations/create_notes_table.dart';

class DatabaseHelper {
  // Instance unique de la classe
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  // Constructeur factory qui retourne toujours la même instance
  factory DatabaseHelper() {
    return _instance;
  }

  // Constructeur privé pour le singleton
  DatabaseHelper._internal();

  // Récupère la base de données, la crée si elle n'existe pas
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialise la base de données
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Crée les tables lors de la première création de la base
  Future _onCreate(Database db, int version) async {
    await createUsersTable(db);
    await createTachesTable(db);
  }

  // Met à jour la base lors d’un changement de version
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await createUsersTable(db);
    await createTachesTable(db);
  }

  // Ferme la connexion à la base de données
  Future close() async {
    final db = await database;
    db.close();
  }
}
