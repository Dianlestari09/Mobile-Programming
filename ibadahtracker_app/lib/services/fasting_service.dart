import '../models/fasting_model.dart';
import 'database_helper.dart';

class FastingService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Tandai hari sebagai hari puasa
  Future<bool> markFastingDay({
    required int userId,
    required DateTime date,
    String fastingType = 'Sunnah',
    String? notes,
    bool reminderSet = false,
  }) async {
    try {
      final fasting = FastingRecord(
        userId: userId,
        fastingDate: date,
        fastingType: fastingType,
        notes: notes,
        reminderSet: reminderSet,
      );

      await _dbHelper.insertFasting(fasting);
      return true;
    } catch (e) {
      print('Error marking fasting day: $e');
      return false;
    }
  }

  /// Hapus hari puasa
  Future<bool> unmarkFastingDay({
    required int userId,
    required DateTime date,
  }) async {
    try {
      await _dbHelper.deleteFastingByDate(userId, date);
      return true;
    } catch (e) {
      print('Error unmarking fasting day: $e');
      return false;
    }
  }

  /// Toggle fasting day (mark/unmark)
  Future<bool> toggleFastingDay({
    required int userId,
    required DateTime date,
    String fastingType = 'Sunnah',
    String? notes,
  }) async {
    try {
      final existing = await _dbHelper.getFastingByDate(userId, date);

      if (existing != null) {
        // Unmark if already marked
        await _dbHelper.deleteFasting(existing.id!);
      } else {
        // Mark as fasting day
        await markFastingDay(
          userId: userId,
          date: date,
          fastingType: fastingType,
          notes: notes,
        );
      }

      return true;
    } catch (e) {
      print('Error toggling fasting day: $e');
      return false;
    }
  }

  /// Update fasting record
  Future<bool> updateFastingRecord({
    required int id,
    String? fastingType,
    String? notes,
    bool? reminderSet,
  }) async {
    try {
      final existing = await _dbHelper.database.then((db) async {
        final maps = await db.query(
          'fasting_calendar',
          where: 'id = ?',
          whereArgs: [id],
        );
        if (maps.isEmpty) return null;
        return FastingRecord.fromMap(maps.first);
      });

      if (existing == null) return false;

      final updated = existing.copyWith(
        fastingType: fastingType,
        notes: notes,
        reminderSet: reminderSet,
      );

      await _dbHelper.updateFasting(updated);
      return true;
    } catch (e) {
      print('Error updating fasting record: $e');
      return false;
    }
  }

  /// Cek apakah tanggal tertentu adalah hari puasa
  Future<bool> isFastingDay({
    required int userId,
    required DateTime date,
  }) async {
    try {
      final fasting = await _dbHelper.getFastingByDate(userId, date);
      return fasting != null;
    } catch (e) {
      print('Error checking fasting day: $e');
      return false;
    }
  }

  /// Ambil detail puasa untuk tanggal tertentu
  Future<FastingRecord?> getFastingDetails({
    required int userId,
    required DateTime date,
  }) async {
    try {
      return await _dbHelper.getFastingByDate(userId, date);
    } catch (e) {
      print('Error getting fasting details: $e');
      return null;
    }
  }

  /// Ambil semua hari puasa dalam bulan tertentu
  Future<Set<DateTime>> getFastingDaysInMonth({
    required int userId,
    required int year,
    required int month,
  }) async {
    try {
      final fastingRecords = await _dbHelper.getFastingInMonth(
        userId,
        year,
        month,
      );

      return fastingRecords.map((record) => record.fastingDate).toSet();
    } catch (e) {
      print('Error getting fasting days in month: $e');
      return {};
    }
  }

  /// Ambil semua record puasa dalam range tanggal
  Future<List<FastingRecord>> getFastingHistory({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      return await _dbHelper.getFastingInRange(userId, startDate, endDate);
    } catch (e) {
      print('Error getting fasting history: $e');
      return [];
    }
  }

  /// Hitung total hari puasa user
  Future<int> getTotalFastingDays(int userId) async {
    try {
      return await _dbHelper.getTotalFastingDays(userId);
    } catch (e) {
      print('Error getting total fasting days: $e');
      return 0;
    }
  }

  /// Ambil statistik puasa bulanan
  Future<Map<String, dynamic>> getMonthlyStats({
    required int userId,
    required int year,
    required int month,
  }) async {
    try {
      final fastingRecords = await _dbHelper.getFastingInMonth(
        userId,
        year,
        month,
      );

      final statsByType = await _dbHelper.getFastingStatsByType(
        userId,
        year,
        month,
      );

      return {
        'total_days': fastingRecords.length,
        'by_type': statsByType,
        'sunnah': statsByType['Sunnah'] ?? 0,
        'wajib': statsByType['Wajib'] ?? 0,
        'qadha': statsByType['Qadha'] ?? 0,
        'nadzar': statsByType['Nadzar'] ?? 0,
      };
    } catch (e) {
      print('Error getting monthly fasting stats: $e');
      return {
        'total_days': 0,
        'by_type': {},
        'sunnah': 0,
        'wajib': 0,
        'qadha': 0,
        'nadzar': 0,
      };
    }
  }

  /// Batch mark multiple fasting days
  Future<bool> batchMarkFastingDays({
    required int userId,
    required List<DateTime> dates,
    String fastingType = 'Sunnah',
    String? notes,
  }) async {
    try {
      for (var date in dates) {
        await markFastingDay(
          userId: userId,
          date: date,
          fastingType: fastingType,
          notes: notes,
        );
      }
      return true;
    } catch (e) {
      print('Error batch marking fasting days: $e');
      return false;
    }
  }

  /// Hapus semua hari puasa dalam range tertentu
  Future<bool> clearFastingInRange({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final records = await _dbHelper.getFastingInRange(
        userId,
        startDate,
        endDate,
      );

      for (var record in records) {
        if (record.id != null) {
          await _dbHelper.deleteFasting(record.id!);
        }
      }

      return true;
    } catch (e) {
      print('Error clearing fasting in range: $e');
      return false;
    }
  }

  /// Check if today is a fasting day
  Future<bool> isFastingToday(int userId) async {
    return await isFastingDay(
      userId: userId,
      date: DateTime.now(),
    );
  }

  /// Get upcoming fasting days (next 7 days)
  Future<List<FastingRecord>> getUpcomingFastingDays(int userId) async {
    try {
      final today = DateTime.now();
      final nextWeek = today.add(const Duration(days: 7));

      return await _dbHelper.getFastingInRange(userId, today, nextWeek);
    } catch (e) {
      print('Error getting upcoming fasting days: $e');
      return [];
    }
  }
}
