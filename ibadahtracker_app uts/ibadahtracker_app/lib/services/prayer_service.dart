import '../models/prayer_model.dart';
import 'database_helper.dart';

class PrayerService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  /// Simpan atau update status sholat
  Future<bool> savePrayerStatus({
    required int userId,
    required DateTime date,
    required String prayerName,
    required bool isCompleted,
    String? notes,
    String? location,
    String? prayerTime,
  }) async {
    try {
      // Check if record exists
      final existingPrayers = await _dbHelper.getPrayersByDate(userId, date);
      final existingPrayer = existingPrayers.firstWhere(
        (p) => p.prayerName == prayerName,
        orElse: () => PrayerRecord(
          userId: userId,
          prayerDate: date,
          prayerName: prayerName,
          isCompleted: false,
        ),
      );

      if (existingPrayer.id != null) {
        // Update existing record
        final updatedPrayer = existingPrayer.copyWith(
          isCompleted: isCompleted,
          notes: notes,
          location: location,
          prayerTime: prayerTime,
          updatedAt: DateTime.now(),
        );
        await _dbHelper.updatePrayer(updatedPrayer);
      } else {
        // Insert new record
        final newPrayer = PrayerRecord(
          userId: userId,
          prayerDate: date,
          prayerName: prayerName,
          isCompleted: isCompleted,
          notes: notes,
          location: location,
          prayerTime: prayerTime,
        );
        await _dbHelper.insertPrayer(newPrayer);
      }

      return true;
    } catch (e) {
      print('Error saving prayer status: $e');
      return false;
    }
  }

  /// Ambil semua status sholat untuk hari tertentu
  Future<Map<String, Map<String, dynamic>>> getPrayerStatusForDate({
    required int userId,
    required DateTime date,
  }) async {
    try {
      final prayers = await _dbHelper.getPrayersByDate(userId, date);

      // Convert to Map format yang sesuai dengan UI yang ada
      final Map<String, Map<String, dynamic>> prayerStatus = {
        'Shubuh': {'status': false, 'note': ''},
        'Dzuhur': {'status': false, 'note': ''},
        'Ashar': {'status': false, 'note': ''},
        'Maghrib': {'status': false, 'note': ''},
        'Isya': {'status': false, 'note': ''},
      };

      for (var prayer in prayers) {
        if (prayerStatus.containsKey(prayer.prayerName)) {
          prayerStatus[prayer.prayerName] = {
            'status': prayer.isCompleted,
            'note': prayer.notes ?? '',
            'time': prayer.prayerTime,
            'location': prayer.location,
            'id': prayer.id,
          };
        }
      }

      return prayerStatus;
    } catch (e) {
      print('Error getting prayer status: $e');
      return {
        'Shubuh': {'status': false, 'note': ''},
        'Dzuhur': {'status': false, 'note': ''},
        'Ashar': {'status': false, 'note': ''},
        'Maghrib': {'status': false, 'note': ''},
        'Isya': {'status': false, 'note': ''},
      };
    }
  }

  /// Ambil history sholat dalam range tanggal
  Future<List<PrayerRecord>> getPrayerHistory({
    required int userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      return await _dbHelper.getPrayersInRange(userId, startDate, endDate);
    } catch (e) {
      print('Error getting prayer history: $e');
      return [];
    }
  }

  /// Ambil statistik sholat bulanan
  Future<Map<String, dynamic>> getMonthlyStats({
    required int userId,
    required int year,
    required int month,
  }) async {
    try {
      final stats = await _dbHelper.getPrayerStats(userId, year, month);

      // Hitung persentase
      final total = stats['total'] ?? 0;
      final completed = stats['completed'] ?? 0;
      final percentage = total > 0 ? (completed / total * 100).round() : 0;

      return {
        'total_prayers': total,
        'completed_prayers': completed,
        'missed_prayers': total - completed,
        'completion_percentage': percentage,
      };
    } catch (e) {
      print('Error getting monthly stats: $e');
      return {
        'total_prayers': 0,
        'completed_prayers': 0,
        'missed_prayers': 0,
        'completion_percentage': 0,
      };
    }
  }

  /// Hapus catatan sholat
  Future<bool> deletePrayerRecord(int id) async {
    try {
      await _dbHelper.deletePrayer(id);
      return true;
    } catch (e) {
      print('Error deleting prayer record: $e');
      return false;
    }
  }

  /// Cek apakah semua sholat hari ini sudah selesai
  Future<bool> isAllPrayersCompletedToday(int userId) async {
    try {
      final today = DateTime.now();
      final prayers = await _dbHelper.getPrayersByDate(userId, today);

      if (prayers.isEmpty) return false;

      return prayers.length == 5 && prayers.every((p) => p.isCompleted);
    } catch (e) {
      print('Error checking prayers completion: $e');
      return false;
    }
  }

  /// Ambil sholat yang belum dilakukan hari ini
  Future<List<String>> getMissedPrayersToday(int userId) async {
    try {
      final today = DateTime.now();
      final prayers = await _dbHelper.getPrayersByDate(userId, today);

      final allPrayers = ['Shubuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya'];
      final completedPrayers =
          prayers.where((p) => p.isCompleted).map((p) => p.prayerName).toList();

      return allPrayers
          .where((name) => !completedPrayers.contains(name))
          .toList();
    } catch (e) {
      print('Error getting missed prayers: $e');
      return [];
    }
  }

  /// Batch save - simpan semua sholat sekaligus
  Future<bool> batchSavePrayerStatus({
    required int userId,
    required DateTime date,
    required Map<String, Map<String, dynamic>> prayerStatus,
  }) async {
    try {
      for (var entry in prayerStatus.entries) {
        await savePrayerStatus(
          userId: userId,
          date: date,
          prayerName: entry.key,
          isCompleted: entry.value['status'] as bool,
          notes: entry.value['note'] as String?,
        );
      }
      return true;
    } catch (e) {
      print('Error batch saving prayer status: $e');
      return false;
    }
  }
}
