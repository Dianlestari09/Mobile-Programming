import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/mysql_service.dart';
import '../repositories/prayer_mysql_repository.dart';
import '../repositories/fasting_mysql_repository.dart';
import '../models/prayer_model.dart';
import '../models/fasting_model.dart';

class HistoryPage extends StatefulWidget {
  final int userId;

  const HistoryPage({super.key, required this.userId});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with SingleTickerProviderStateMixin {
  final MySQLService _mysql = MySQLService.instance;
  final PrayerMySQLRepository _prayerRepo = PrayerMySQLRepository();
  final FastingMySQLRepository _fastingRepo = FastingMySQLRepository();

  late TabController _tabController;
  bool _isLoading = true;
  String _errorMessage = '';

  
  List<PrayerRecord> _prayers = [];
  List<FastingRecord> _fastings = [];

  
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      
      final isConnected = await _mysql.testConnection();

      if (!isConnected) {
        throw Exception('MySQL tidak terhubung');
      }

      
      final prayers = await _prayerRepo.getPrayersInRange(
        widget.userId,
        _startDate,
        _endDate,
      );

      
      final fastings = await _fastingRepo.getFastingInRange(
        widget.userId,
        _startDate,
        _endDate,
      );

      setState(() {
        _prayers = prayers;
        _fastings = fastings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2E7D32),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadHistory();
    }
  }

  Future<void> _deletePrayer(PrayerRecord prayer) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Sholat'),
        content: Text(
            'Apakah Anda yakin ingin menghapus data sholat ${prayer.prayerName} pada ${DateFormat('dd MMM yyyy', 'id_ID').format(prayer.prayerDate)}?'),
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
      try {
        final success = await _prayerRepo.deletePrayer(prayer.id!);
        if (success) {
          setState(() {
            _prayers.remove(prayer);
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Data sholat berhasil dihapus'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _editPrayer(PrayerRecord prayer) async {
    final TextEditingController noteController =
        TextEditingController(text: prayer.notes);
    bool? newStatus = prayer.isCompleted;

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit Sholat ${prayer.prayerName}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Tanggal: ${DateFormat('dd MMM yyyy', 'id_ID').format(prayer.prayerDate)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    RadioListTile<bool>(
                      title: const Text('Selesai'),
                      value: true,
                      groupValue: newStatus,
                      onChanged: (value) {
                        setDialogState(() {
                          newStatus = value;
                        });
                      },
                    ),
                    RadioListTile<bool>(
                      title: const Text('Tidak'),
                      value: false,
                      groupValue: newStatus,
                      onChanged: (value) {
                        setDialogState(() {
                          newStatus = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      
                      final success = await _prayerRepo.savePrayer(
                        userId: prayer.userId,
                        date: prayer.prayerDate,
                        prayerName: prayer.prayerName,
                        isCompleted: newStatus ?? false,
                        notes: noteController.text.trim().isEmpty
                            ? null
                            : noteController.text.trim(),
                        prayerTime: prayer.prayerTime,
                        location: prayer.location,
                      );

                      if (success) {
                        
                        await _loadHistory();
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('✅ Data sholat berhasil diperbarui'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('❌ Error: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteFasting(FastingRecord fasting) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Data Puasa'),
        content: Text(
            'Apakah Anda yakin ingin menghapus data puasa ${fasting.fastingType} pada ${DateFormat('dd MMM yyyy', 'id_ID').format(fasting.fastingDate)}?'),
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
      try {
        final success = await _fastingRepo.unmarkFastingDay(
          widget.userId,
          fasting.fastingDate,
        );
        if (success) {
          setState(() {
            _fastings.remove(fasting);
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Data puasa berhasil dihapus'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Ibadah'),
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
            icon: const Icon(Icons.date_range),
            onPressed: _selectDateRange,
            tooltip: 'Pilih Tanggal',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _loadHistory,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 8),
                Text(
                  '${DateFormat('dd MMM yyyy', 'id_ID').format(_startDate)} - ${DateFormat('dd MMM yyyy', 'id_ID').format(_endDate)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                    ? _buildErrorWidget()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildPrayerHistory(),
                          _buildFastingHistory(),
                        ],
                      ),
          ),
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
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Gagal Memuat Riwayat',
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
              onPressed: _loadHistory,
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

  Widget _buildPrayerHistory() {
    if (_prayers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Belum ada riwayat sholat',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    
    final Map<String, List<PrayerRecord>> groupedPrayers = {};
    for (var prayer in _prayers) {
      final dateKey = DateFormat('yyyy-MM-dd').format(prayer.prayerDate);
      groupedPrayers.putIfAbsent(dateKey, () => []).add(prayer);
    }

    final sortedKeys = groupedPrayers.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedKeys.length,
      itemBuilder: (context, index) {
        final dateKey = sortedKeys[index];
        final prayers = groupedPrayers[dateKey]!;
        final date = DateTime.parse(dateKey);

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              ...prayers.map((prayer) => _buildPrayerTile(prayer)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPrayerTile(PrayerRecord prayer) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: prayer.isCompleted
            ? Colors.green.withOpacity(0.2)
            : Colors.red.withOpacity(0.2),
        child: Icon(
          prayer.isCompleted ? Icons.check : Icons.close,
          color: prayer.isCompleted ? Colors.green : Colors.red,
        ),
      ),
      title: Text(
        prayer.prayerName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (prayer.prayerTime != null) Text('🕐 ${prayer.prayerTime}'),
          if (prayer.location != null) Text('📍 ${prayer.location}'),
          if (prayer.notes != null && prayer.notes!.isNotEmpty)
            Text('📝 ${prayer.notes}'),
        ],
      ),
      trailing: PopupMenuButton(
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, size: 20),
                SizedBox(width: 8),
                Text('Edit'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, size: 20, color: Colors.red),
                SizedBox(width: 8),
                Text('Hapus', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
        onSelected: (value) {
          if (value == 'edit') {
            _editPrayer(prayer);
          } else if (value == 'delete') {
            _deletePrayer(prayer);
          }
        },
      ),
    );
  }

  Widget _buildFastingHistory() {
    if (_fastings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Belum ada riwayat puasa',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    
    final sortedFastings = List<FastingRecord>.from(_fastings)
      ..sort((a, b) => b.fastingDate.compareTo(a.fastingDate));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedFastings.length,
      itemBuilder: (context, index) {
        final fasting = sortedFastings[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  _getFastingColor(fasting.fastingType).withOpacity(0.2),
              child: Icon(
                _getFastingIcon(fasting.fastingType),
                color: _getFastingColor(fasting.fastingType),
              ),
            ),
            title: Text(
              DateFormat('EEEE, dd MMMM yyyy', 'id_ID')
                  .format(fasting.fastingDate),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Jenis: ${fasting.fastingType}'),
                if (fasting.notes != null && fasting.notes!.isNotEmpty)
                  Text('📝 ${fasting.notes}'),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteFasting(fasting),
            ),
          ),
        );
      },
    );
  }

  Color _getFastingColor(String? type) {
    switch (type) {
      case 'Wajib':
        return Colors.purple;
      case 'Sunnah':
        return Colors.green;
      case 'Qadha':
        return Colors.orange;
      case 'Nadzar':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getFastingIcon(String? type) {
    switch (type) {
      case 'Wajib':
        return Icons.star;
      case 'Sunnah':
        return Icons.favorite;
      case 'Qadha':
        return Icons.restore;
      case 'Nadzar':
        return Icons.commit;
      default:
        return Icons.calendar_month;
    }
  }
}
