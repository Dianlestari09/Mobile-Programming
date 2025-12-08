import 'package:flutter/material.dart';
import '../services/mysql_service.dart';
import '../repositories/prayer_mysql_repository.dart';
import '../repositories/fasting_mysql_repository.dart';

/// Halaman untuk testing koneksi MySQL langsung
/// ⚠️ WARNING: Hanya untuk development/testing!
class MySQLTestPage extends StatefulWidget {
  const MySQLTestPage({super.key});

  @override
  State<MySQLTestPage> createState() => _MySQLTestPageState();
}

class _MySQLTestPageState extends State<MySQLTestPage> {
  final MySQLService _mysql = MySQLService.instance;
  final PrayerMySQLRepository _prayerRepo = PrayerMySQLRepository();
  final FastingMySQLRepository _fastingRepo = FastingMySQLRepository();

  String _resultText = 'Tekan tombol untuk test koneksi MySQL...';
  bool _isLoading = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    setState(() => _isLoading = true);

    final isConnected = await _mysql.testConnection();

    setState(() {
      _isConnected = isConnected;
      _resultText = isConnected
          ? '✅ MySQL Connected!\n\nServer: localhost\nDatabase: ibadah_tracker'
          : '❌ MySQL Not Connected\n\nPastikan:\n1. MySQL server berjalan\n2. Database ibadah_tracker sudah dibuat\n3. Username & password di mysql_config.dart benar';
      _isLoading = false;
    });
  }

  Future<void> _testDatabaseInfo() async {
    setState(() {
      _isLoading = true;
      _resultText = 'Getting database info...';
    });

    try {
      final info = await _mysql.getDatabaseInfo();

      setState(() {
        _resultText = '''
✅ DATABASE INFO

Database: ${info['database']}
Total Tables: ${info['total_tables']}
MySQL Version: ${info['version']}
Status: ${info['connected'] ? 'Connected' : 'Disconnected'}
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

  Future<void> _testPrayerOperations() async {
    setState(() {
      _isLoading = true;
      _resultText = 'Testing prayer operations...';
    });

    try {
      final userId = 1;
      final today = DateTime.now();

      // 1. Save prayer
      await _prayerRepo.savePrayer(
        userId: userId,
        date: today,
        prayerName: 'Shubuh',
        isCompleted: true,
        notes: 'Test dari Flutter MySQL Direct Connection',
        prayerTime: '04:30',
        location: 'Test Location',
      );

      // 2. Get prayers
      final prayers = await _prayerRepo.getPrayersByDate(userId, today);

      // 3. Get stats
      final stats = await _prayerRepo.getPrayerStats(
        userId,
        today.year,
        today.month,
      );

      setState(() {
        _resultText = '''
✅ PRAYER TEST BERHASIL!

📊 Data Hari Ini:
  Total Prayers: ${prayers.length}
  
${prayers.map((p) => '  ${p.prayerName}: ${p.isCompleted ? '✓' : '✗'} ${p.notes ?? ''}').join('\n')}

📈 Statistik Bulan Ini:
  Total: ${stats['total']}
  Selesai: ${stats['completed']}
  Persentase: ${stats['percentage']}%

✅ Semua operasi berhasil!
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

  Future<void> _testFastingOperations() async {
    setState(() {
      _isLoading = true;
      _resultText = 'Testing fasting operations...';
    });

    try {
      final userId = 1;
      final today = DateTime.now();

      // 1. Mark fasting day
      await _fastingRepo.markFastingDay(
        userId: userId,
        date: today,
        fastingType: 'Sunnah',
        notes: 'Test Puasa Senin dari Flutter',
      );

      // 2. Check if fasting
      final isFasting = await _fastingRepo.isFastingDay(userId, today);

      // 3. Get fasting days in month
      final fastingDays = await _fastingRepo.getFastingDaysInMonth(
        userId,
        today.year,
        today.month,
      );

      // 4. Get stats by type
      final stats = await _fastingRepo.getFastingStatsByType(
        userId,
        today.year,
        today.month,
      );

      // 5. Get total
      final total = await _fastingRepo.getTotalFastingDays(userId);

      setState(() {
        _resultText = '''
✅ FASTING TEST BERHASIL!

📅 Status Hari Ini:
  Puasa: ${isFasting ? '✓ Ya' : '✗ Tidak'}

📊 Bulan Ini:
  Total Hari: ${fastingDays.length}

📈 Berdasarkan Tipe:
${stats.entries.map((e) => '  ${e.key}: ${e.value} hari').join('\n')}

💯 Total Sepanjang Waktu:
  ${total} hari puasa

✅ Semua operasi berhasil!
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

  Future<void> _testRawQuery() async {
    setState(() {
      _isLoading = true;
      _resultText = 'Executing raw query...';
    });

    try {
      // Test SELECT query
      final users = await _mysql.query('SELECT * FROM users LIMIT 5');

      // Test COUNT query
      final prayerCount =
          await _mysql.query('SELECT COUNT(*) as total FROM prayer_tracking');
      final fastingCount =
          await _mysql.query('SELECT COUNT(*) as total FROM fasting_calendar');

      setState(() {
        _resultText = '''
✅ RAW QUERY BERHASIL!

👥 Users (${users.length} rows):
${users.map((u) => '  - ${u['full_name']} (${u['email']})').join('\n')}

📊 Record Count:
  Prayer Tracking: ${prayerCount.first['total']}
  Fasting Calendar: ${fastingCount.first['total']}

✅ Query executed successfully!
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

  @override
  void dispose() {
    _mysql.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧪 MySQL Direct Connection Test'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isConnected ? Icons.check_circle : Icons.error),
            onPressed: _checkConnection,
            tooltip: 'Check Connection',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Warning Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '⚠️ Development Mode Only!\nJangan gunakan di production',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Connection Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isConnected ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isConnected ? Colors.green : Colors.red,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isConnected ? Icons.cloud_done : Icons.cloud_off,
                    color: _isConnected ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isConnected ? 'MySQL Connected' : 'MySQL Disconnected',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isConnected
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Test Buttons
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testDatabaseInfo,
              icon: const Icon(Icons.info),
              label: const Text('Database Info'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 8),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testPrayerOperations,
              icon: const Icon(Icons.mosque),
              label: const Text('Test Prayer Operations'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 8),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testFastingOperations,
              icon: const Icon(Icons.calendar_month),
              label: const Text('Test Fasting Operations'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 8),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testRawQuery,
              icon: const Icon(Icons.code),
              label: const Text('Test Raw Query'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 24),

            // Result Display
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
                            Text('Processing...'),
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
