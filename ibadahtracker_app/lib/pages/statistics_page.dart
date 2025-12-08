import 'package:flutter/material.dart';
import '../services/mysql_service.dart';
import '../repositories/prayer_mysql_repository.dart';
import '../repositories/fasting_mysql_repository.dart';

class StatisticsPage extends StatefulWidget {
  final int userId;

  const StatisticsPage({super.key, required this.userId});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  final MySQLService _mysql = MySQLService.instance;
  final PrayerMySQLRepository _prayerRepo = PrayerMySQLRepository();
  final FastingMySQLRepository _fastingRepo = FastingMySQLRepository();

  late TabController _tabController;
  bool _isLoading = true;
  bool _useMySQLConnection = false;
  String _errorMessage = '';

  
  Map<String, dynamic> _prayerStatsThisMonth = {};
  Map<String, dynamic> _prayerStatsLastMonth = {};

  
  Map<String, dynamic> _fastingStatsThisMonth = {};
  int _totalFastingDays = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStatistics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      
      final isConnected = await _mysql.testConnection();

      if (!isConnected) {
        throw Exception('MySQL tidak terhubung');
      }

      setState(() {
        _useMySQLConnection = true;
      });

      
      final now = DateTime.now();
      final lastMonth = DateTime(now.year, now.month - 1);

      final prayerStatsThis = await _prayerRepo.getPrayerStats(
        widget.userId,
        now.year,
        now.month,
      );

      final prayerStatsLast = await _prayerRepo.getPrayerStats(
        widget.userId,
        lastMonth.year,
        lastMonth.month,
      );

      
      final fastingStatsThis = await _fastingRepo.getFastingStatsByType(
        widget.userId,
        now.year,
        now.month,
      );

      final totalFasting =
          await _fastingRepo.getTotalFastingDays(widget.userId);

      setState(() {
        _prayerStatsThisMonth = prayerStatsThis;
        _prayerStatsLastMonth = prayerStatsLast;
        _fastingStatsThisMonth = fastingStatsThis;
        _totalFastingDays = totalFasting;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Ibadah'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.mosque), text: 'Sholat'),
            Tab(icon: Icon(Icons.calendar_month), text: 'Puasa'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadStatistics,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? _buildErrorWidget()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPrayerStatistics(),
                    _buildFastingStatistics(),
                  ],
                ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Gagal Memuat Statistik',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadStatistics,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerStatistics() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          
          _buildConnectionStatusBanner(),
          const SizedBox(height: 16),

          
          _buildSectionTitle('Bulan Ini'),
          const SizedBox(height: 8),
          _buildPrayerStatsCard(_prayerStatsThisMonth, isCurrentMonth: true),
          const SizedBox(height: 24),

          
          _buildSectionTitle('Bulan Lalu'),
          const SizedBox(height: 8),
          _buildPrayerStatsCard(_prayerStatsLastMonth, isCurrentMonth: false),
          const SizedBox(height: 24),

          
          _buildComparisonCard(),
        ],
      ),
    );
  }

  Widget _buildFastingStatistics() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          
          _buildConnectionStatusBanner(),
          const SizedBox(height: 16),

          
          _buildTotalFastingCard(),
          const SizedBox(height: 16),

          
          _buildSectionTitle('Puasa Bulan Ini (Berdasarkan Jenis)'),
          const SizedBox(height: 8),
          _buildFastingTypeCard(),
        ],
      ),
    );
  }

  Widget _buildConnectionStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            _useMySQLConnection ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _useMySQLConnection
              ? Colors.green.shade200
              : Colors.orange.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _useMySQLConnection ? Icons.cloud_done : Icons.cloud_off,
            color: _useMySQLConnection
                ? Colors.green.shade700
                : Colors.orange.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _useMySQLConnection
                  ? 'Terhubung ke MySQL Database'
                  : 'Menggunakan SQLite (Offline)',
              style: TextStyle(
                color: _useMySQLConnection
                    ? Colors.green.shade700
                    : Colors.orange.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2E7D32),
      ),
    );
  }

  Widget _buildPrayerStatsCard(Map<String, dynamic> stats,
      {required bool isCurrentMonth}) {
    if (stats.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Text(
              'Belum ada data ${isCurrentMonth ? 'bulan ini' : 'bulan lalu'}',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    final completed = stats['completed'] ?? 0;
    final total = stats['total'] ?? 0;
    final percentage =
        total > 0 ? (completed / total * 100).toStringAsFixed(1) : '0.0';

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: total > 0 ? completed / total : 0,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getProgressColor(completed / (total > 0 ? total : 1)),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percentage%',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      const Text(
                        'Selesai',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: Colors.grey.shade300),
            const SizedBox(height: 16),

            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  icon: Icons.check_circle,
                  label: 'Selesai',
                  value: completed.toString(),
                  color: Colors.green,
                ),
                _buildStatItem(
                  icon: Icons.cancel,
                  label: 'Terlewat',
                  value: (total - completed).toString(),
                  color: Colors.red,
                ),
                _buildStatItem(
                  icon: Icons.list,
                  label: 'Total',
                  value: total.toString(),
                  color: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalFastingCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(
              Icons.calendar_today,
              size: 48,
              color: Color(0xFF2E7D32),
            ),
            const SizedBox(height: 12),
            Text(
              _totalFastingDays.toString(),
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
              ),
            ),
            const Text(
              'Total Hari Puasa',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFastingTypeCard() {
    if (_fastingStatsThisMonth.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Text(
              'Belum ada data puasa bulan ini',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: _fastingStatsThisMonth.entries.map((entry) {
            return _buildFastingTypeRow(entry.key, entry.value);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFastingTypeRow(String type, int count) {
    final IconData icon;
    final Color color;

    switch (type) {
      case 'Wajib':
        icon = Icons.star;
        color = Colors.purple;
        break;
      case 'Sunnah':
        icon = Icons.favorite;
        color = Colors.green;
        break;
      case 'Qadha':
        icon = Icons.restore;
        color = Colors.orange;
        break;
      case 'Nadzar':
        icon = Icons.commit;
        color = Colors.blue;
        break;
      default:
        icon = Icons.calendar_month;
        color = Colors.grey;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              type,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '$count hari',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard() {
    final thisCompleted = _prayerStatsThisMonth['completed'] ?? 0;
    final lastCompleted = _prayerStatsLastMonth['completed'] ?? 0;
    final diff = thisCompleted - lastCompleted;
    final isImprovement = diff > 0;

    return Card(
      elevation: 2,
      color: isImprovement ? Colors.green.shade50 : Colors.orange.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              isImprovement ? Icons.trending_up : Icons.trending_down,
              size: 48,
              color: isImprovement ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 12),
            Text(
              isImprovement ? 'Meningkat!' : 'Menurun',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isImprovement
                    ? Colors.green.shade700
                    : Colors.orange.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${diff.abs()} sholat ${isImprovement ? 'lebih banyak' : 'lebih sedikit'} dari bulan lalu',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Color _getProgressColor(double progress) {
    if (progress >= 0.8) return Colors.green;
    if (progress >= 0.5) return Colors.orange;
    return Colors.red;
  }
}
