import 'package:flutter/material.dart';
import 'services/database_helper.dart';
import 'services/prayer_service.dart';
import 'services/fasting_service.dart';

/// Halaman untuk testing database functionality
class TestDatabasePage extends StatefulWidget {
  const TestDatabasePage({super.key});

  @override
  State<TestDatabasePage> createState() => _TestDatabasePageState();
}

class _TestDatabasePageState extends State<TestDatabasePage> {
  final PrayerService _prayerService = PrayerService();
  final FastingService _fastingService = FastingService();
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  String _resultText = 'Tekan tombol untuk test database...';
  bool _isLoading = false;

  Future<void> _testPrayerDatabase() async {
    setState(() {
      _isLoading = true;
      _resultText = 'Testing Prayer Database...';
    });

    try {
      final userId = 1;
      final today = DateTime.now();

      // Test 1: Save prayer
      await _prayerService.savePrayerStatus(
        userId: userId,
        date: today,
        prayerName: 'Shubuh',
        isCompleted: true,
        notes: 'Test prayer at ${today.toString()}',
        prayerTime: '04:30',
        location: 'Test Location',
      );

      // Test 2: Get prayer status
      final status = await _prayerService.getPrayerStatusForDate(
        userId: userId,
        date: today,
      );

      // Test 3: Get monthly stats
      final stats = await _prayerService.getMonthlyStats(
        userId: userId,
        year: today.year,
        month: today.month,
      );

      // Test 4: Get database info
      final dbInfo = await _dbHelper.getDatabaseInfo();

      setState(() {
        _resultText = '''
✅ PRAYER DATABASE TEST BERHASIL!

📊 Prayer Status Hari Ini:
${status.entries.map((e) => '  ${e.key}: ${e.value['status'] ? '✓' : '✗'} ${e.value['note']}').join('\n')}

📈 Statistik Bulan Ini:
  Total Sholat: ${stats['total_prayers']}
  Selesai: ${stats['completed_prayers']}
  Persentase: ${stats['completion_percentage']}%

💾 Database Info:
  Prayer Records: ${dbInfo['prayer_records']}
  Fasting Records: ${dbInfo['fasting_records']}

✅ Semua test PASSED!
        ''';
      });
    } catch (e) {
      setState(() {
        _resultText = '❌ ERROR:\n$e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testFastingDatabase() async {
    setState(() {
      _isLoading = true;
      _resultText = 'Testing Fasting Database...';
    });

    try {
      final userId = 1;
      final today = DateTime.now();

      // Test 1: Mark fasting day
      await _fastingService.markFastingDay(
        userId: userId,
        date: today,
        fastingType: 'Sunnah',
        notes: 'Test fasting at ${today.toString()}',
      );

      // Test 2: Check if fasting day
      final isFasting = await _fastingService.isFastingDay(
        userId: userId,
        date: today,
      );

      // Test 3: Get fasting days in month
      final fastingDays = await _fastingService.getFastingDaysInMonth(
        userId: userId,
        year: today.year,
        month: today.month,
      );

      // Test 4: Get monthly stats
      final stats = await _fastingService.getMonthlyStats(
        userId: userId,
        year: today.year,
        month: today.month,
      );

      // Test 5: Get database info
      final dbInfo = await _dbHelper.getDatabaseInfo();

      setState(() {
        _resultText = '''
✅ FASTING DATABASE TEST BERHASIL!

📅 Status Hari Ini:
  Puasa: ${isFasting ? '✓ Ya' : '✗ Tidak'}

📈 Statistik Bulan Ini:
  Total Hari: ${stats['total_days']}
  Sunnah: ${stats['sunnah']}
  Wajib: ${stats['wajib']}
  Qadha: ${stats['qadha']}

💾 Database Info:
  Prayer Records: ${dbInfo['prayer_records']}
  Fasting Records: ${dbInfo['fasting_records']}

📆 Hari Puasa Bulan Ini:
  ${fastingDays.length} hari

✅ Semua test PASSED!
        ''';
      });
    } catch (e) {
      setState(() {
        _resultText = '❌ ERROR:\n$e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _clearDatabase() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Konfirmasi'),
        content: const Text('Hapus semua data dari database?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _isLoading = true;
        _resultText = 'Menghapus database...';
      });

      try {
        await _dbHelper.clearAllData();
        final dbInfo = await _dbHelper.getDatabaseInfo();

        setState(() {
          _resultText = '''
✅ DATABASE BERHASIL DIHAPUS!

💾 Database Info:
  Prayer Records: ${dbInfo['prayer_records']}
  Fasting Records: ${dbInfo['fasting_records']}
          ''';
        });
      } catch (e) {
        setState(() {
          _resultText = '❌ ERROR:\n$e';
        });
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧪 Test Database'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tombol Test
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testPrayerDatabase,
              icon: const Icon(Icons.mosque),
              label: const Text('Test Prayer Database'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testFastingDatabase,
              icon: const Icon(Icons.calendar_month),
              label: const Text('Test Fasting Database'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _clearDatabase,
              icon: const Icon(Icons.delete_forever),
              label: const Text('Clear All Data'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 24),

            // Result Text
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: _isLoading
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Loading...'),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: Text(
                          _resultText,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
