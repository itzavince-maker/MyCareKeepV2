import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/medication.dart';
import '../models/medication_log.dart';
import '../models/note.dart';
import '../models/appointment.dart';
import '../models/todo_item.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  // Ensure database is initialized early in app startup
  Future<void> init() async {
    await database;
  }

  Future<Database> get database async {
    _database ??= await _initDB('mycarekeep.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // Enforce foreign key constraints
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Medications table
    await db.execute('''
      CREATE TABLE medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        strength TEXT,
        frequency INTEGER,
        usage_method TEXT,
        morning INTEGER DEFAULT 0,
        noon INTEGER DEFAULT 0,
        evening INTEGER DEFAULT 0,
        bedtime INTEGER DEFAULT 0,
        start_date TEXT,
        stop_date TEXT,
        stop_reason TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Medication logs table
    await db.execute('''
      CREATE TABLE medication_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medication_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        morning_taken INTEGER DEFAULT 0,
        noon_taken INTEGER DEFAULT 0,
        evening_taken INTEGER DEFAULT 0,
        bedtime_taken INTEGER DEFAULT 0,
        FOREIGN KEY (medication_id) REFERENCES medications (id) ON DELETE CASCADE
      )
    ''');

    // Notes table
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT,
        appointment_date TEXT,
        healthcare_provider TEXT,
        specialty TEXT,
        diagnosis TEXT,
        follow_up_date TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Appointments table
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT,
        healthcare_provider TEXT,
        specialty TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Todo items table
    await db.execute('''
      CREATE TABLE todo_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        completed INTEGER DEFAULT 0,
        due_date TEXT,
        priority INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  // Medication CRUD operations
  Future<int> insertMedication(Medication medication) async {
    final db = await database;
    return await db.insert('medications', medication.toMap());
  }

  Future<List<Medication>> getAllMedications() async {
    final db = await database;
    final maps = await db.query('medications', orderBy: 'name');
    return maps.map((map) => Medication.fromMap(map)).toList();
  }

  Future<Medication?> getMedication(int id) async {
    final db = await database;
    final maps = await db.query(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Medication.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateMedication(Medication medication) async {
    final db = await database;
    return await db.update(
      'medications',
      medication.toMap(),
      where: 'id = ?',
      whereArgs: [medication.id],
    );
  }

  Future<int> deleteMedication(int id) async {
    final db = await database;
    return await db.delete(
      'medications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Medication log operations
  Future<int> insertMedicationLog(MedicationLog log) async {
    final db = await database;
    return await db.insert('medication_logs', log.toMap());
  }

  Future<List<MedicationLog>> getMedicationLogsForDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'medication_logs',
      where: 'date = ?',
      whereArgs: [date],
    );
    return maps.map((map) => MedicationLog.fromMap(map)).toList();
  }

  Future<MedicationLog?> getMedicationLog(int medicationId, String date) async {
    final db = await database;
    final maps = await db.query(
      'medication_logs',
      where: 'medication_id = ? AND date = ?',
      whereArgs: [medicationId, date],
    );
    if (maps.isNotEmpty) {
      return MedicationLog.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateMedicationLog(MedicationLog log) async {
    final db = await database;
    // If id is known, update by id; otherwise, update by unique (medication_id, date)
    if (log.id != null) {
      return await db.update(
        'medication_logs',
        log.toMap(),
        where: 'id = ?',
        whereArgs: [log.id],
      );
    }
    return await db.update(
      'medication_logs',
      log.toMap(),
      where: 'medication_id = ? AND date = ?',
      whereArgs: [log.medicationId, log.date],
    );
  }

  // Notes CRUD operations
  Future<int> insertNote(Note note) async {
    final db = await database;
    return await db.insert('notes', note.toMap());
  }

  Future<List<Note>> getAllNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'created_at DESC');
    return maps.map((map) => Note.fromMap(map)).toList();
  }

  Future<Note?> getNote(int id) async {
    final db = await database;
    final maps = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Note.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateNote(Note note) async {
    final db = await database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Appointment CRUD operations
  Future<int> insertAppointment(Appointment appointment) async {
    final db = await database;
    return await db.insert('appointments', appointment.toMap());
  }

  Future<List<Appointment>> getAllAppointments() async {
    final db = await database;
    final maps = await db.query('appointments', orderBy: 'date');
    return maps.map((map) => Appointment.fromMap(map)).toList();
  }

  Future<List<Appointment>> getAppointmentsForDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'appointments',
      where: 'date = ?',
      whereArgs: [date],
    );
    return maps.map((map) => Appointment.fromMap(map)).toList();
  }

  Future<int> updateAppointment(Appointment appointment) async {
    final db = await database;
    return await db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  Future<int> deleteAppointment(int id) async {
    final db = await database;
    return await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Todo items CRUD operations
  Future<int> insertTodoItem(TodoItem todoItem) async {
    final db = await database;
    return await db.insert('todo_items', todoItem.toMap());
  }

  Future<List<TodoItem>> getAllTodoItems() async {
    final db = await database;
    final maps = await db.query('todo_items', orderBy: 'created_at DESC');
    return maps.map((map) => TodoItem.fromMap(map)).toList();
  }

  Future<int> updateTodoItem(TodoItem todoItem) async {
    final db = await database;
    return await db.update(
      'todo_items',
      todoItem.toMap(),
      where: 'id = ?',
      whereArgs: [todoItem.id],
    );
  }

  Future<int> deleteTodoItem(int id) async {
    final db = await database;
    return await db.delete(
      'todo_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

