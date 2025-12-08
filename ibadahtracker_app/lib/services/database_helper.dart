import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/prayer_model.dart';
import '../models/fasting_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ibadah_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Table for Prayer Tracking
    await db.execute('''
      CREATE TABLE prayer_tracking (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        prayer_date TEXT NOT NULL,
        prayer_name TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        prayer_time TEXT,
        location TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE(user_id, prayer_date, prayer_name)
      )
    ''');

    // Table for Fasting Calendar
    await db.execute('''
      CREATE TABLE fasting_calendar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        fasting_date TEXT NOT NULL,
        fasting_type TEXT DEFAULT 'Sunnah',
        notes TEXT,
        reminder_set INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE(user_id, fasting_date)
      )
    ''');

    // Indexes for better performance
    await db.execute('''
      CREATE INDEX idx_prayer_date ON prayer_tracking(prayer_date)
    ''');

    await db.execute('''
      CREATE INDEX idx_prayer_user_date ON prayer_tracking(user_id, prayer_date)
    ''');

    await db.execute('''
      CREATE INDEX idx_fasting_date ON fasting_calendar(fasting_date)
    ''');

    await db.execute('''
      CREATE INDEX idx_fasting_user_date ON fasting_calendar(user_id, fasting_date)
    ''');
  }

  // ==================== PRAYER TRACKING CRUD ====================

  /// CREATE: Insert prayer record
  Future<int> insertPrayer(PrayerRecord prayer) async {
    final db = await database;
    return await db.insert(
      'prayer_tracking',
      prayer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// READ: Get all prayers for a specific date
  Future<List<PrayerRecord>> getPrayersByDate(int userId, DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];

    final maps = await db.query(
      'prayer_tracking',
      where: 'user_id = ? AND prayer_date = ?',
      whereArgs: [userId, dateStr],
      orderBy: 'prayer_name',
    );

    return maps.map((map) => PrayerRecord.fromMap(map)).toList();
  }

  /// READ: Get prayers in date range
  Future<List<PrayerRecord>> getPrayersInRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final startStr = startDate.toIso8601String().split('T')[0];
    final endStr = endDate.toIso8601String().split('T')[0];

    final maps = await db.query(
      'prayer_tracking',
      where: 'user_id = ? AND prayer_date BETWEEN ? AND ?',
      whereArgs: [userId, startStr, endStr],
      orderBy: 'prayer_date DESC, prayer_name',
    );

    return maps.map((map) => PrayerRecord.fromMap(map)).toList();
  }

  /// READ: Get single prayer by ID
  Future<PrayerRecord?> getPrayerById(int id) async {
    final db = await database;
    final maps = await db.query(
      'prayer_tracking',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return PrayerRecord.fromMap(maps.first);
  }

  /// UPDATE: Update prayer record
  Future<int> updatePrayer(PrayerRecord prayer) async {
    final db = await database;
    return await db.update(
      'prayer_tracking',
      prayer.toMap(),
      where: 'id = ?',
      whereArgs: [prayer.id],
    );
  }

  /// DELETE: Delete prayer record
  Future<int> deletePrayer(int id) async {
    final db = await database;
    return await db.delete(
      'prayer_tracking',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// GET: Prayer statistics for a month
  Future<Map<String, int>> getPrayerStats(
      int userId, int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String().split('T')[0];
    final endDate =
        DateTime(year, month + 1, 0).toIso8601String().split('T')[0];

    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_prayers,
        SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completed_prayers
      FROM prayer_tracking
      WHERE user_id = ? AND prayer_date BETWEEN ? AND ?
    ''', [userId, startDate, endDate]);

    return {
      'total': result.first['total_prayers'] as int? ?? 0,
      'completed': result.first['completed_prayers'] as int? ?? 0,
    };
  }

  // ==================== FASTING CALENDAR CRUD ====================

  /// CREATE: Insert fasting record
  Future<int> insertFasting(FastingRecord fasting) async {
    final db = await database;
    return await db.insert(
      'fasting_calendar',
      fasting.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// READ: Get fasting record by date
  Future<FastingRecord?> getFastingByDate(int userId, DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];

    final maps = await db.query(
      'fasting_calendar',
      where: 'user_id = ? AND fasting_date = ?',
      whereArgs: [userId, dateStr],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return FastingRecord.fromMap(maps.first);
  }

  /// READ: Get all fasting days in a month
  Future<List<FastingRecord>> getFastingInMonth(
    int userId,
    int year,
    int month,
  ) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String().split('T')[0];
    final endDate =
        DateTime(year, month + 1, 0).toIso8601String().split('T')[0];

    final maps = await db.query(
      'fasting_calendar',
      where: 'user_id = ? AND fasting_date BETWEEN ? AND ?',
      whereArgs: [userId, startDate, endDate],
      orderBy: 'fasting_date',
    );

    return maps.map((map) => FastingRecord.fromMap(map)).toList();
  }

  /// READ: Get all fasting days in date range
  Future<List<FastingRecord>> getFastingInRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final startStr = startDate.toIso8601String().split('T')[0];
    final endStr = endDate.toIso8601String().split('T')[0];

    final maps = await db.query(
      'fasting_calendar',
      where: 'user_id = ? AND fasting_date BETWEEN ? AND ?',
      whereArgs: [userId, startStr, endStr],
      orderBy: 'fasting_date',
    );

    return maps.map((map) => FastingRecord.fromMap(map)).toList();
  }

  /// UPDATE: Update fasting record
  Future<int> updateFasting(FastingRecord fasting) async {
    final db = await database;
    return await db.update(
      'fasting_calendar',
      fasting.toMap(),
      where: 'id = ?',
      whereArgs: [fasting.id],
    );
  }

  /// DELETE: Delete fasting record
  Future<int> deleteFasting(int id) async {
    final db = await database;
    return await db.delete(
      'fasting_calendar',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// DELETE: Delete fasting by date
  Future<int> deleteFastingByDate(int userId, DateTime date) async {
    final db = await database;
    final dateStr = date.toIso8601String().split('T')[0];
    return await db.delete(
      'fasting_calendar',
      where: 'user_id = ? AND fasting_date = ?',
      whereArgs: [userId, dateStr],
    );
  }

  /// GET: Count total fasting days
  Future<int> getTotalFastingDays(int userId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as total
      FROM fasting_calendar
      WHERE user_id = ?
    ''', [userId]);

    return result.first['total'] as int? ?? 0;
  }

  /// GET: Count fasting days by type
  Future<Map<String, int>> getFastingStatsByType(
      int userId, int year, int month) async {
    final db = await database;
    final startDate = DateTime(year, month, 1).toIso8601String().split('T')[0];
    final endDate =
        DateTime(year, month + 1, 0).toIso8601String().split('T')[0];

    final result = await db.rawQuery('''
      SELECT fasting_type, COUNT(*) as count
      FROM fasting_calendar
      WHERE user_id = ? AND fasting_date BETWEEN ? AND ?
      GROUP BY fasting_type
    ''', [userId, startDate, endDate]);

    return {
      for (var row in result) row['fasting_type'] as String: row['count'] as int
    };
  }

  // ==================== UTILITY METHODS ====================

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  /// Clear all data (for testing/reset)
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('prayer_tracking');
    await db.delete('fasting_calendar');
  }

  /// Get database size info
  Future<Map<String, int>> getDatabaseInfo() async {
    final db = await database;

    final prayerCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM prayer_tracking'),
    );

    final fastingCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM fasting_calendar'),
    );

    return {
      'prayer_records': prayerCount ?? 0,
      'fasting_records': fastingCount ?? 0,
    };
  }
}
