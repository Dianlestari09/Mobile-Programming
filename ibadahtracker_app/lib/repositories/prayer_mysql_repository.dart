import '../services/mysql_service.dart';
import '../models/prayer_model.dart';



class PrayerMySQLRepository {
  final MySQLService _db = MySQLService.instance;

  
  Future<bool> savePrayer({
    required int userId,
    required DateTime date,
    required String prayerName,
    required bool isCompleted,
    String? notes,
    String? prayerTime,
    String? location,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

     
      final existing = await _db.query(
        'SELECT id FROM prayer_tracking WHERE user_id = ? AND prayer_date = ? AND prayer_name = ?',
        [userId, dateStr, prayerName],
      );

      if (existing.isNotEmpty) {
       
        final affectedRows = await _db.execute(
          '''UPDATE prayer_tracking 
             SET is_completed = ?, prayer_time = ?, location = ?, notes = ?, updated_at = NOW()
             WHERE user_id = ? AND prayer_date = ? AND prayer_name = ?''',
          [
            isCompleted ? 1 : 0,
            prayerTime,
            location,
            notes,
            userId,
            dateStr,
            prayerName
          ],
        );
        return affectedRows > 0;
      } else {
       
        final affectedRows = await _db.execute(
          '''INSERT INTO prayer_tracking 
             (user_id, prayer_date, prayer_name, is_completed, prayer_time, location, notes, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, NOW(), NOW())''',
          [
            userId,
            dateStr,
            prayerName,
            isCompleted ? 1 : 0,
            prayerTime,
            location,
            notes
          ],
        );
        return affectedRows > 0;
      }
    } catch (e) {
      print('❌ Save Prayer Error: $e');
      return false;
    }
  }

  
  Future<List<PrayerRecord>> getPrayersByDate(int userId, DateTime date) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];

      final results = await _db.query(
        '''SELECT * FROM prayer_tracking 
           WHERE user_id = ? AND prayer_date = ?
           ORDER BY FIELD(prayer_name, 'Shubuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya')''',
        [userId, dateStr],
      );

      return results.map((row) => PrayerRecord.fromMap(row)).toList();
    } catch (e) {
      print('❌ Get Prayers By Date Error: $e');
      return [];
    }
  }

  
  Future<List<PrayerRecord>> getPrayersInRange(
    int userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final startStr = startDate.toIso8601String().split('T')[0];
      final endStr = endDate.toIso8601String().split('T')[0];

      final results = await _db.query(
        '''SELECT * FROM prayer_tracking 
           WHERE user_id = ? AND prayer_date BETWEEN ? AND ?
           ORDER BY prayer_date DESC, FIELD(prayer_name, 'Shubuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya')''',
        [userId, startStr, endStr],
      );

      return results.map((row) => PrayerRecord.fromMap(row)).toList();
    } catch (e) {
      print('❌ Get Prayers In Range Error: $e');
      return [];
    }
  }

  
  Future<Map<String, dynamic>> getPrayerStats(
      int userId, int year, int month) async {
    try {
      final results = await _db.query(
        '''SELECT 
             COUNT(*) as total,
             SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completed,
             SUM(CASE WHEN is_completed = 0 THEN 1 ELSE 0 END) as missed
           FROM prayer_tracking
           WHERE user_id = ? AND YEAR(prayer_date) = ? AND MONTH(prayer_date) = ?''',
        [userId, year, month],
      );

      if (results.isNotEmpty) {
        final row = results.first;
       
        final total = (row['total'] is int)
            ? row['total'] as int
            : (row['total'] as num).toInt();
        final completed = (row['completed'] is int)
            ? row['completed'] as int
            : ((row['completed'] as num?) ?? 0).toInt();
        final missed = (row['missed'] is int)
            ? row['missed'] as int
            : ((row['missed'] as num?) ?? 0).toInt();

        return {
          'total': total,
          'completed': completed,
          'missed': missed,
          'percentage': total > 0 ? ((completed / total) * 100).round() : 0,
        };
      }

      return {'total': 0, 'completed': 0, 'missed': 0, 'percentage': 0};
    } catch (e) {
      print('❌ Get Prayer Stats Error: $e');
      return {'total': 0, 'completed': 0, 'missed': 0, 'percentage': 0};
    }
  }

  
  Future<bool> deletePrayer(int id) async {
    try {
      final affectedRows = await _db.execute(
        'DELETE FROM prayer_tracking WHERE id = ?',
        [id],
      );
      return affectedRows > 0;
    } catch (e) {
      print('❌ Delete Prayer Error: $e');
      return false;
    }
  }

  
  Future<bool> isAllPrayersCompletedToday(int userId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final results = await _db.query(
        '''SELECT COUNT(*) as total, SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completed
           FROM prayer_tracking
           WHERE user_id = ? AND prayer_date = ?''',
        [userId, today],
      );

      if (results.isNotEmpty) {
        final total = results.first['total'] as int? ?? 0;
        final completed = results.first['completed'] as int? ?? 0;
        return total == 5 && completed == 5;
      }

      return false;
    } catch (e) {
      print('❌ Check All Prayers Completed Error: $e');
      return false;
    }
  }
}
