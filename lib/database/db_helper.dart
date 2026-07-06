import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/patient_model.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> getDatabase() async {
    if (_database != null) {
      return _database!;
    }

    _database = await initDatabase();
    return _database!;
  }

  static Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), 'clinic_v2.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE patients(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            age TEXT,
            gender TEXT,
            phone TEXT,
            disease TEXT,
            medicine TEXT,
            visitDate TEXT,
            updatedAt TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insertPatient(Patient patient) async {
    final db = await getDatabase();

    return await db.insert(
      'patients',
      patient.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Patient>> getPatients() async {
    final db = await getDatabase();

    final List<Map<String, dynamic>> maps = await db.query(
      'patients',
      orderBy: 'updatedAt DESC, id DESC',
    );

    return List.generate(maps.length, (index) {
      return Patient.fromMap(maps[index]);
    });
  }

  static Future<int> updatePatient(Patient patient) async {
    final db = await getDatabase();

    Patient updatedPatient = Patient(
      id: patient.id,
      name: patient.name,
      age: patient.age,
      gender: patient.gender,
      phone: patient.phone,
      disease: patient.disease,
      medicine: patient.medicine,
      visitDate: patient.visitDate,
      updatedAt: DateTime.now().toIso8601String(),
    );

    return await db.update(
      'patients',
      updatedPatient.toMap(),
      where: 'id = ?',
      whereArgs: [patient.id],
    );
  }

  static Future<int> markPatientAsRecent(int id) async {
    final db = await getDatabase();

    return await db.update(
      'patients',
      {
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deletePatient(int id) async {
    final db = await getDatabase();

    return await db.delete(
      'patients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
