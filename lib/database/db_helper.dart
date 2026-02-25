import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';

import '../models/strain.dart';
import '../models/breeding_pair.dart';
import '../models/fry_batch.dart';
import '../models/weekly_update.dart';
import '../models/breeder_fish.dart';
import '../models/ancestry_node.dart';
import '../models/mortality_log.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;
  final _uuid = const Uuid();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'molly_master_breeder.db');

    return await openDatabase(
      path,
      version: 14, // Incremented version to 14
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS weekly_updates');
      await db.execute('DROP TABLE IF EXISTS fry_batches');
      await db.execute('DROP TABLE IF EXISTS breeding_pairs');
      await db.execute('DROP TABLE IF EXISTS breeder_fishes');
      await _onCreate(db, newVersion);
    }
    if (oldVersion < 3) {
      await db.execute("ALTER TABLE breeder_fishes ADD COLUMN origin TEXT DEFAULT 'Bought'");
      await db.execute("ALTER TABLE breeder_fishes ADD COLUMN source_batch_id TEXT");
    }
    if (oldVersion < 4) {
      await db.execute("ALTER TABLE breeder_fishes ADD COLUMN status TEXT DEFAULT 'Active'");
      await db.execute('''
        CREATE TABLE sales_records (
          id TEXT PRIMARY KEY,
          item_type TEXT NOT NULL,
          item_id TEXT NOT NULL,
          item_name TEXT NOT NULL,
          sale_date TEXT NOT NULL,
          buyer_name TEXT,
          price REAL NOT NULL,
          quantity INTEGER NOT NULL,
          notes TEXT,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE water_logs (
          id TEXT PRIMARY KEY,
          log_date TEXT NOT NULL,
          temperature REAL,
          ph REAL,
          ammonia REAL,
          nitrite REAL,
          nitrate REAL,
          notes TEXT,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute("ALTER TABLE water_logs ADD COLUMN tank_id TEXT");
      await db.execute("ALTER TABLE water_logs ADD COLUMN tank_type TEXT DEFAULT 'General'");
    }
    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE tanks (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          location TEXT,
          capacity REAL,
          notes TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      await db.execute("ALTER TABLE breeder_fishes ADD COLUMN tank_id TEXT");
      await db.execute("ALTER TABLE breeding_pairs ADD COLUMN tank_id TEXT");
      await db.execute("ALTER TABLE fry_batches ADD COLUMN tank_id TEXT");
    }
    if (oldVersion < 9) {
      await db.execute("ALTER TABLE tanks ADD COLUMN image_path TEXT");
    }
    if (oldVersion < 10) {
      await _createTasksTable(db);
    }
    if (oldVersion < 11) {
      await db.execute("ALTER TABLE fry_batches ADD COLUMN count INTEGER DEFAULT 0");
      await db.execute("ALTER TABLE fry_batches ADD COLUMN strain_id TEXT");
    }
    if (oldVersion < 12) {
      await db.execute("ALTER TABLE breeder_fishes ADD COLUMN is_bulk INTEGER DEFAULT 0");
      await db.execute("ALTER TABLE breeder_fishes ADD COLUMN quantity INTEGER DEFAULT 1");
      await _createMortalityLogsTable(db);
    }
    if (oldVersion < 13) {
      await _createTreatmentLogsTable(db);
    }
    if (oldVersion < 14) { // Migration for version 14
      await db.execute('''
        CREATE TABLE inventory (
          id TEXT PRIMARY KEY,
          item_name TEXT NOT NULL,
          type TEXT NOT NULL,
          total_quantity REAL NOT NULL,
          current_quantity REAL NOT NULL,
          unit TEXT NOT NULL,
          daily_consumption_rate REAL NOT NULL,
          last_updated TEXT NOT NULL,
          notes TEXT
        )
      ''');
    }
  }

  Future<void> _createMortalityLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE mortality_logs (
        id TEXT PRIMARY KEY,
        fish_id TEXT NOT NULL,
        log_date TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        reason TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (fish_id) REFERENCES breeder_fishes (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _createTreatmentLogsTable(Database db) async {
    await db.execute('''
      CREATE TABLE treatment_logs (
        id TEXT PRIMARY KEY,
        tank_id TEXT,
        fish_id TEXT,
        disease_name TEXT NOT NULL,
        medication TEXT NOT NULL,
        dosage TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        status TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (tank_id) REFERENCES tanks (id) ON DELETE CASCADE,
        FOREIGN KEY (fish_id) REFERENCES breeder_fishes (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE strains (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        visual_color TEXT,
        dorsal_fin_traits TEXT,
        tail_fin_traits TEXT,
        anal_fin_traits TEXT,
        eye_color TEXT,
        pattern_description TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    
    await db.execute('''
      CREATE TABLE breeder_fishes (
        id TEXT PRIMARY KEY,
        strain_id TEXT,
        name TEXT NOT NULL,
        gender TEXT NOT NULL,
        birth_date TEXT,
        physical_characteristics TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL,
        origin TEXT DEFAULT 'Bought',
        source_batch_id TEXT,
        status TEXT DEFAULT 'Active',
        tank_id TEXT,
        is_bulk INTEGER DEFAULT 0,
        quantity INTEGER DEFAULT 1,
        FOREIGN KEY (strain_id) REFERENCES strains (id) ON DELETE SET NULL,
        FOREIGN KEY (source_batch_id) REFERENCES fry_batches (id) ON DELETE SET NULL,
        FOREIGN KEY (tank_id) REFERENCES tanks (id) ON DELETE SET NULL
      )
    ''');

    await _createMortalityLogsTable(db);
    await _createTreatmentLogsTable(db);

    await db.execute('''
      CREATE TABLE breeding_pairs (
        id TEXT PRIMARY KEY,
        strain_id TEXT,
        male_fish_id TEXT NOT NULL,
        female_fish_ids TEXT NOT NULL,
        start_date TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL,
        tank_id TEXT,
        FOREIGN KEY (strain_id) REFERENCES strains (id) ON DELETE SET NULL,
        FOREIGN KEY (male_fish_id) REFERENCES breeder_fishes (id) ON DELETE CASCADE,
        FOREIGN KEY (tank_id) REFERENCES tanks (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE fry_batches (
        id TEXT PRIMARY KEY,
        breeding_pair_id TEXT,
        birth_date TEXT NOT NULL,
        initial_count INTEGER NOT NULL DEFAULT 0,
        count INTEGER DEFAULT 0,
        image_path TEXT,
        created_at TEXT NOT NULL,
        tank_id TEXT,
        strain_id TEXT,
        FOREIGN KEY (breeding_pair_id) REFERENCES breeding_pairs (id) ON DELETE SET NULL,
        FOREIGN KEY (tank_id) REFERENCES tanks (id) ON DELETE SET NULL,
        FOREIGN KEY (strain_id) REFERENCES strains (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE weekly_updates (
        id TEXT PRIMARY KEY,
        fry_batch_id TEXT,
        week_number INTEGER NOT NULL,
        male_count INTEGER DEFAULT 0,
        female_count INTEGER DEFAULT 0,
        survival_rate REAL DEFAULT 0.0,
        avg_size REAL DEFAULT 0.0,
        max_size REAL DEFAULT 0.0,
        min_size REAL DEFAULT 0.0,
        best_quality_image TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (fry_batch_id) REFERENCES fry_batches (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE sales_records (
        id TEXT PRIMARY KEY,
        item_type TEXT NOT NULL,
        item_id TEXT NOT NULL,
        item_name TEXT NOT NULL,
        sale_date TEXT NOT NULL,
        buyer_name TEXT,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE water_logs (
        id TEXT PRIMARY KEY,
        log_date TEXT NOT NULL,
        temperature REAL,
        ph REAL,
        ammonia REAL,
        nitrite REAL,
        nitrate REAL,
        notes TEXT,
        tank_id TEXT,
        tank_type TEXT DEFAULT 'General',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tanks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        location TEXT,
        capacity REAL,
        notes TEXT,
        image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');
    await _createTasksTable(db);
  }

  Future<String> generateTankName(String type) async {
    final db = await database;
    final maps = await db.query(
      'tanks',
      where: 'type = ?',
      whereArgs: [type],
    );
    final count = maps.length + 1;
    return '$type Tank $count';
  }

  Future<void> _createTasksTable(Database db) async {
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        notes TEXT,
        due_date TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        source_id TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ── Strain CRUD ──────────────────────────────────────────────────────

  Future<String> insertStrain(Strain strain) async {
    final db = await database;
    final data = strain.toMap();
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('strains', data);
    return id;
  }

  Future<List<Strain>> getStrains() async {
    final db = await database;
    final maps = await db.query('strains', orderBy: 'created_at DESC');
    return maps.map((m) => Strain.fromMap(m)).toList();
  }

  Future<Strain?> getStrain(String id) async {
    final db = await database;
    final maps = await db.query('strains', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Strain.fromMap(maps.first);
  }

  Future<void> updateStrain(Strain strain) async {
    final db = await database;
    await db.update('strains', strain.toMap(),
        where: 'id = ?', whereArgs: [strain.id]);
  }

  Future<void> deleteStrain(String id) async {
    final db = await database;
    await db.delete('strains', where: 'id = ?', whereArgs: [id]);
  }

  // ── Breeder Fish CRUD ───────────────────────────────────────────────

  Future<String> insertBreederFish(BreederFish fish) async {
    final db = await database;
    final data = fish.toMap();
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('breeder_fishes', data);
    return id;
  }

  Future<List<BreederFish>> getBreederFishes() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        f.*, 
        s.name as strain_name, 
        fb.birth_date as source_batch_name,
        m.name as parent_male_name
      FROM breeder_fishes f
      LEFT JOIN strains s ON f.strain_id = s.id
      LEFT JOIN fry_batches fb ON f.source_batch_id = fb.id
      LEFT JOIN breeding_pairs bp ON fb.breeding_pair_id = bp.id
      LEFT JOIN breeder_fishes m ON bp.male_fish_id = m.id
      ORDER BY f.created_at DESC
    ''');
    return maps.map((m) => BreederFish.fromMap(m)).toList();
  }

  Future<BreederFish?> getBreederFish(String id) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT 
        f.*, 
        s.name as strain_name, 
        fb.birth_date as source_batch_name,
        m.name as parent_male_name
      FROM breeder_fishes f
      LEFT JOIN strains s ON f.strain_id = s.id
      LEFT JOIN fry_batches fb ON f.source_batch_id = fb.id
      LEFT JOIN breeding_pairs bp ON fb.breeding_pair_id = bp.id
      LEFT JOIN breeder_fishes m ON bp.male_fish_id = m.id
      WHERE f.id = ?
    ''', [id]);
    if (maps.isEmpty) return null;
    return BreederFish.fromMap(maps.first);
  }

  Future<void> updateBreederFish(BreederFish fish) async {
    final db = await database;
    await db.update('breeder_fishes', fish.toMap(),
        where: 'id = ?', whereArgs: [fish.id]);
  }

  Future<void> deleteBreederFish(String id) async {
    final db = await database;
    await db.delete('breeder_fishes', where: 'id = ?', whereArgs: [id]);
  }

  // --- Treatment Logs ---

  Future<List<Map<String, dynamic>>> getTreatmentLogs() async {
    final db = await database;
    return await db.query('treatment_logs', orderBy: 'start_date DESC');
  }

  Future<List<Map<String, dynamic>>> getTreatmentLogsByTank(String tankId) async {
    final db = await database;
    return await db.query('treatment_logs',
        where: 'tank_id = ?', whereArgs: [tankId], orderBy: 'start_date DESC');
  }

  Future<List<Map<String, dynamic>>> getTreatmentLogsByFish(String fishId) async {
    final db = await database;
    return await db.query('treatment_logs',
        where: 'fish_id = ?', whereArgs: [fishId], orderBy: 'start_date DESC');
  }

  Future<String> insertTreatmentLog(Map<String, dynamic> row) async {
    final db = await database;
    final rowWithId = {...row};
    if (rowWithId['id'] == null) {
      rowWithId['id'] = _uuid.v4();
    }
    await db.insert('treatment_logs', rowWithId);
    return rowWithId['id'];
  }

  Future<void> updateTreatmentLog(Map<String, dynamic> row) async {
    final db = await database;
    await db.update(
      'treatment_logs',
      row,
      where: 'id = ?',
      whereArgs: [row['id']],
    );
  }

  Future<void> deleteTreatmentLog(String id) async {
    final db = await database;
    await db.delete('treatment_logs', where: 'id = ?', whereArgs: [id]);
  }

  // --- End ---

  // --- Mortality Log Operations ---

  Future<String> insertMortalityLog(MortalityLog log) async {
    final db = await database;
    final id = log.id ?? _uuid.v4();
    final data = log.toMap();
    data['id'] = id;
    await db.insert('mortality_logs', data);
    return id;
  }

  Future<List<MortalityLog>> getMortalityLogs(String fishId) async {
    final db = await database;
    final maps = await db.query(
      'mortality_logs',
      where: 'fish_id = ?',
      whereArgs: [fishId],
      orderBy: 'log_date DESC',
    );
    return maps.map((m) => MortalityLog.fromMap(m)).toList();
  }

  Future<void> deleteMortalityLog(String id) async {
    final db = await database;
    await db.delete('mortality_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<AncestryNode?> getFishAncestry(String fishId) async {
    final db = await database;

    final fishMaps = await db.query('breeder_fishes', where: 'id = ?', whereArgs: [fishId]);
    if (fishMaps.isEmpty) return null;

    final fishMap = fishMaps.first;
    final node = AncestryNode(
      id: fishMap['id'] as String,
      name: fishMap['name'] as String,
      gender: fishMap['gender'] as String,
      imagePath: fishMap['image_path'] as String?,
      origin: fishMap['origin'] as String? ?? 'Bought',
    );

    if (node.origin == 'Bred' && fishMap['source_batch_id'] != null) {
      final batchMaps = await db.query('fry_batches', where: 'id = ?', whereArgs: [fishMap['source_batch_id']]);
      if (batchMaps.isNotEmpty) {
        final pairId = batchMaps.first['breeding_pair_id'];
        if (pairId != null) {
          final pairMaps = await db.query('breeding_pairs', where: 'id = ?', whereArgs: [pairId]);
          if (pairMaps.isNotEmpty) {
            final pairMap = pairMaps.first;

            final parents = <AncestryNode>[];

            if (pairMap['male_fish_id'] != null) {
              final maleAncestor = await getFishAncestry(pairMap['male_fish_id'] as String);
              if (maleAncestor != null) parents.add(maleAncestor);
            }

            if (pairMap['female_fish_ids'] != null) {
              try {
                final femaleIds = jsonDecode(pairMap['female_fish_ids'] as String) as List<dynamic>;
                for (var fId in femaleIds) {
                  final femaleAncestor = await getFishAncestry(fId.toString());
                  if (femaleAncestor != null) parents.add(femaleAncestor);
                }
              } catch (_) {}
            }

            return AncestryNode(
              id: node.id,
              name: node.name,
              gender: node.gender,
              imagePath: node.imagePath,
              origin: node.origin,
              parents: parents,
            );
          }
        }
      }
    }

    return node;
  }

  // ── Breeding Pair CRUD ───────────────────────────────────────────────

  Future<String> insertBreedingPair(BreedingPair pair) async {
    final db = await database;
    final data = pair.toMap();
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('breeding_pairs', data);
    return id;
  }

  Future<List<BreedingPair>> getBreedingPairs() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT bp.*, s.name as strain_name
      FROM breeding_pairs bp
      LEFT JOIN strains s ON bp.strain_id = s.id
      ORDER BY bp.created_at DESC
    ''');
    return maps.map((m) => BreedingPair.fromMap(m)).toList();
  }

  Future<BreedingPair?> getBreedingPair(String id) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT bp.*, s.name as strain_name
      FROM breeding_pairs bp
      LEFT JOIN strains s ON bp.strain_id = s.id
      WHERE bp.id = ?
    ''', [id]);
    if (maps.isEmpty) return null;
    return BreedingPair.fromMap(maps.first);
  }

  Future<void> updateBreedingPair(BreedingPair pair) async {
    final db = await database;
    await db.update('breeding_pairs', pair.toMap(),
        where: 'id = ?', whereArgs: [pair.id]);
  }

  Future<void> deleteBreedingPair(String id) async {
    final db = await database;
    await db.delete('breeding_pairs', where: 'id = ?', whereArgs: [id]);
  }

  // ── Fry Batch CRUD ──────────────────────────────────────────────────

  Future<String> insertFryBatch(FryBatch batch) async {
    final db = await database;
    final data = batch.toMap();
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('fry_batches', data);
    return id;
  }

  Future<List<FryBatch>> getFryBatches() async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT fb.*, m.name as male_name, 'Multiple' as female_name, s.name as strain_name, s.id as strain_id
      FROM fry_batches fb
      LEFT JOIN breeding_pairs bp ON fb.breeding_pair_id = bp.id
      LEFT JOIN breeder_fishes m ON bp.male_fish_id = m.id
      LEFT JOIN strains s ON bp.strain_id = s.id
      ORDER BY fb.created_at DESC
    ''');
    return maps.map((m) => FryBatch.fromMap(m)).toList();
  }

  Future<FryBatch?> getFryBatch(String id) async {
    final db = await database;
    final maps = await db.rawQuery('''
      SELECT fb.*, m.name as male_name, 'Multiple' as female_name, s.name as strain_name, s.id as strain_id
      FROM fry_batches fb
      LEFT JOIN breeding_pairs bp ON fb.breeding_pair_id = bp.id
      LEFT JOIN breeder_fishes m ON bp.male_fish_id = m.id
      LEFT JOIN strains s ON bp.strain_id = s.id
      WHERE fb.id = ?
    ''', [id]);
    if (maps.isEmpty) return null;
    return FryBatch.fromMap(maps.first);
  }

  Future<void> updateFryBatch(FryBatch batch) async {
    final db = await database;
    await db.update('fry_batches', batch.toMap(),
        where: 'id = ?', whereArgs: [batch.id]);
  }

  Future<void> deleteFryBatch(String id) async {
    final db = await database;
    await db.delete('fry_batches', where: 'id = ?', whereArgs: [id]);
  }

  // ── Weekly Update CRUD ──────────────────────────────────────────────

  Future<String> insertWeeklyUpdate(WeeklyUpdate update) async {
    final db = await database;
    final data = update.toMap();
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('weekly_updates', data);
    return id;
  }

  Future<List<WeeklyUpdate>> getWeeklyUpdates(String fryBatchId) async {
    final db = await database;
    final maps = await db.query(
      'weekly_updates',
      where: 'fry_batch_id = ?',
      whereArgs: [fryBatchId],
      orderBy: 'week_number ASC',
    );
    return maps.map((m) => WeeklyUpdate.fromMap(m)).toList();
  }

  Future<void> updateWeeklyUpdate(WeeklyUpdate update) async {
    final db = await database;
    await db.update('weekly_updates', update.toMap(),
        where: 'id = ?', whereArgs: [update.id]);
  }

  Future<void> deleteWeeklyUpdate(String id) async {
    final db = await database;
    await db.delete('weekly_updates', where: 'id = ?', whereArgs: [id]);
  }

  // ── Database Wipe ───────────────────────────────────────────────────

  Future<void> clearAllStrains() async {
    final db = await database;
    await db.delete('strains');
  }

  Future<void> clearAllBreederFishes() async {
    final db = await database;
    await db.delete('breeder_fishes');
  }

  Future<void> clearAllBreedingPairs() async {
    final db = await database;
    await db.delete('breeding_pairs');
  }

  Future<void> clearAllFryBatches() async {
    final db = await database;
    await db.delete('fry_batches');
    await db.delete('weekly_updates');
  }

  // ── Sales Record CRUD ───────────────────────────────────────────────

  Future<String> insertSaleRecord(Map<String, dynamic> data) async {
    final db = await database;
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('sales_records', data);
    return id;
  }

  Future<List<Map<String, dynamic>>> getSaleRecords() async {
    final db = await database;
    return await db.query('sales_records', orderBy: 'sale_date DESC');
  }

  Future<void> deleteSaleRecord(String id) async {
    final db = await database;
    await db.delete('sales_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllSales() async {
    final db = await database;
    await db.delete('sales_records');
  }

  // ── Water Log CRUD ──────────────────────────────────────────────────

  Future<String> insertWaterLog(Map<String, dynamic> data) async {
    final db = await database;
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('water_logs', data);
    return id;
  }

  Future<List<Map<String, dynamic>>> getWaterLogs() async {
    final db = await database;
    return await db.query('water_logs', orderBy: 'log_date DESC');
  }

  Future<List<Map<String, dynamic>>> getWaterLogsByTank(String tankId, String tankType) async {
    final db = await database;
    return await db.query(
      'water_logs',
      where: 'tank_id = ? AND tank_type = ?',
      whereArgs: [tankId, tankType],
      orderBy: 'log_date DESC',
    );
  }

  Future<void> deleteWaterLog(String id) async {
    final db = await database;
    await db.delete('water_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAllWaterLogs() async {
    final db = await database;
    await db.delete('water_logs');
  }

  // ── App Settings CRUD ───────────────────────────────────────────────

  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final maps = await db.query('app_settings', where: 'key = ?', whereArgs: [key]);
    if (maps.isEmpty) return null;
    return maps.first['value'] as String;
  }

  // ── Tank CRUD ───────────────────────────────────────────────────────

  Future<String> insertTank(Map<String, dynamic> data) async {
    final db = await database;
    final id = data['id'] ?? _uuid.v4();
    data['id'] = id;
    await db.insert('tanks', data);
    return id;
  }

  Future<List<Map<String, dynamic>>> getTanks() async {
    final db = await database;
    return await db.query('tanks', orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> getTank(String id) async {
    final db = await database;
    final maps = await db.query('tanks', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return maps.first;
  }

  Future<void> updateTank(Map<String, dynamic> data) async {
    final db = await database;
    await db.update('tanks', data, where: 'id = ?', whereArgs: [data['id']]);
  }

  Future<void> deleteTank(String id) async {
    final db = await database;
    await db.delete('tanks', where: 'id = ?', whereArgs: [id]);
  }
}
