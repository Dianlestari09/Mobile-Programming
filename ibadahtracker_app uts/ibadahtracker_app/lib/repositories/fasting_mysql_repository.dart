import '../services/mysql_service.dart';
import '../models/fasting_model.dart';

class FastingMySQLRepository {
  final MySQLService _db = MySQLService.instance;

  Future<bool> markFastingDay({
    required int userId,
    required DateTime date,
    String fastingType = 'Sunnah',
    String? notes,
    bool reminderSet = false,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      // Check if exists
      final existing = await _db.query(
        'SELECT id FROM fasting_calendar WHERE user_id = ? AND fasting_date = ?',
        [userId, dateStr],
      );

      if (existing.isEmpty) {
        // INSERT
        final affectedRows = await _db.execute(
          '''INSERT INTO fasting_calendar 
             (user_id, fasting_date, fasting_type, notes, reminder_set, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, NOW(), NOW())''',
          [userId, dateStr, fastingType, notes, reminderSet ? 1 : 0],
        );
        return affectedRows > 0;
      }

      return false; // Already exists
    } catch (e) {
      print('❌ Mark Fasting Day Error: $e');
      return false;
    }
  }

  Future<bool> unmarkFastingDay(int userId, DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final affectedRows = await _db.execute(
        'DELETE FROM fasting_calendar WHERE user_id = ? AND fasting_date = ?',
        [userId, dateStr],
      );

      return affectedRows > 0;
    } catch (e) {
      print('❌ Unmark Fasting Day Error: $e');
      return false;
    }
  }

  Future<bool> isFastingDay(int userId, DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final results = await _db.query(
        'SELECT id FROM fasting_calendar WHERE user_id = ? AND fasting_date = ?',
        [userId, dateStr],
      );

      return results.isNotEmpty;
    } catch (e) {
      print('❌ Check Fasting Day Error: $e');
      return false;
    }
  }

  Future<FastingRecord?> getFastingByDate(int userId, DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final results = await _db.query(
        'SELECT * FROM fasting_calendar WHERE user_id = ? AND fasting_date = ?',
        [userId, dateStr],
      );

      if (results.isNotEmpty) {
        return FastingRecord.fromMap(results.first);
      }

      return null;
    } catch (e) {
      print('❌ Get Fasting By Date Error: $e');
      return null;
    }
  }

  Future<Set<DateTime>> getFastingDaysInMonth(
      int userId, int year, int month) async {
    try {
      final results = await _db.query(
        '''SELECT fasting_date FROM fasting_calendar 
           WHERE user_id = ? AND YEAR(fasting_date) = ? AND MONTH(fasting_date) = ?
           ORDER BY fasting_date''',
        [userId, year, month],
      );

      return results.map((row) {
        final dateStr = row['fasting_date'].toString();
        return DateTime.parse(dateStr);
      }).toSet();
    } catch (e) {
      print('❌ Get Fasting Days In Month Error: $e');
      return {};
    }
  }

  Future<List<FastingRecord>> getFastingInRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final startStr = startDate.toIso8601String().split('T')[0];
      final endStr = endDate.toIso8601String().split('T')[0];

      final results = await _db.query(
        '''SELECT * FROM fasting_calendar 
           WHERE user_id = ? AND fasting_date BETWEEN ? AND ?
           ORDER BY fasting_date DESC''',
        [userId, startStr, endStr],
      );

      return results.map((row) => FastingRecord.fromMap(row)).toList();
    } catch (e) {
      print('❌ Get Fasting In Range Error: $e');
      return [];
    }
  }

  Future<Map<String, int>> getFastingStatsByType(
      int userId, int year, int month) async {
    try {
      final results = await _db.query(
        '''SELECT fasting_type, COUNT(*) as count
           FROM fasting_calendar
           WHERE user_id = ? AND YEAR(fasting_date) = ? AND MONTH(fasting_date) = ?
           GROUP BY fasting_type''',
        [userId, year, month],
      );

      Map<String, int> stats = {};
      for (var row in results) {
        final type = row['fasting_type'] as String;
        final count = row['count'] as int;
        stats[type] = count;
      }

      return stats;
    } catch (e) {
      print('❌ Get Fasting Stats By Type Error: $e');
      return {};
    }
  }

  Future<int> getTotalFastingDays(int userId) async {
    try {
      final results = await _db.query(
        'SELECT COUNT(*) as total FROM fasting_calendar WHERE user_id = ?',
        [userId],
      );

      if (results.isNotEmpty) {
        return results.first['total'] as int? ?? 0;
      }

      return 0;
    } catch (e) {
      print('❌ Get Total Fasting Days Error: $e');
      return 0;
    }
  }

  Future<bool> updateFasting({
    required int id,
    String? fastingType,
    String? notes,
    bool? reminderSet,
  }) async {
    try {
      List<String> updates = [];
      List<dynamic> params = [];

      if (fastingType != null) {
        updates.add('fasting_type = ?');
        params.add(fastingType);
      }
      if (notes != null) {
        updates.add('notes = ?');
        params.add(notes);
      }
      if (reminderSet != null) {
        updates.add('reminder_set = ?');
        params.add(reminderSet ? 1 : 0);
      }

      if (updates.isEmpty) return false;

      updates.add('updated_at = NOW()');
      params.add(id);

      final sql =
          'UPDATE fasting_calendar SET ${updates.join(', ')} WHERE id = ?';
      final affectedRows = await _db.execute(sql, params);

      return affectedRows > 0;
    } catch (e) {
      print('❌ Update Fasting Error: $e');
      return false;
    }
  }
}
