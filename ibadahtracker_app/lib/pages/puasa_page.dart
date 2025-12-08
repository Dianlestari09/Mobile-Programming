import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/fasting_service.dart';
import '../services/mysql_service.dart';
import '../repositories/fasting_mysql_repository.dart';

class PuasaPage extends StatefulWidget {
  final int userId;
  final Function(int) updateFastingDays;

  const PuasaPage({
    super.key,
    required this.userId,
    required this.updateFastingDays,
  });

  @override
  State<PuasaPage> createState() => _PuasaPageState();
}

class _PuasaPageState extends State<PuasaPage> {
  // userId dari parameter widget
  late final int _userId;
  final FastingService _fastingService = FastingService();

  final MySQLService _mysqlService = MySQLService.instance;
  final FastingMySQLRepository _fastingMySQLRepo = FastingMySQLRepository();
  bool _useMySQLConnection =
      false; // Flag untuk menentukan database yang digunakan

  CalendarFormat _calendarFormat = CalendarFormat.month;
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  late Set<DateTime> _fastingDays;
  int _totalFastingDays = 0;

  // Definisikan firstDay dan lastDay dengan range yang aman
  final DateTime _firstDay = DateTime(2023, 1, 1);
  final DateTime _lastDay = DateTime(2025, 12, 31);

  @override
  void initState() {
    super.initState();
    _userId = widget.userId;
    // Pastikan focusedDay berada dalam range firstDay dan lastDay
    final now = DateTime.now();
    _focusedDay =
        now.isBefore(_lastDay) && now.isAfter(_firstDay) ? now : _firstDay;
    _selectedDay = _focusedDay;
    _fastingDays = {};

    _initializeDatabase();
  }

  Future<void> _initializeDatabase() async {
    try {
      // Test MySQL connection
      final isConnected = await _mysqlService.testConnection();

      setState(() {
        _useMySQLConnection = isConnected;
      });

      if (isConnected) {
        print('✅ MySQL Connected - Using MySQL for fasting data');
        await _loadFastingDataFromMySQL();
      } else {
        print('⚠️ MySQL Failed - Using SQLite fallback for fasting data');
        await _loadFastingDataFromSQLite();
      }
    } catch (e) {
      print('❌ Database initialization error: $e');
      setState(() {
        _useMySQLConnection = false;
      });
      await _loadFastingDataFromSQLite();
    }
  }

  Future<void> _loadFastingDataFromMySQL() async {
    try {
      final fastingDays = await _fastingMySQLRepo.getFastingDaysInMonth(
        _userId,
        _focusedDay.year,
        _focusedDay.month,
      );

      if (!mounted) return;

      setState(() {
        _fastingDays = fastingDays;
        _totalFastingDays = fastingDays.length;
        widget.updateFastingDays(_totalFastingDays);
      });
    } catch (e) {
      print('Error loading fasting data from MySQL: $e');
    }
  }

  Future<void> _loadFastingDataFromSQLite() async {
    try {
      final fastingDays = await _fastingService.getFastingDaysInMonth(
        userId: _userId,
        year: _focusedDay.year,
        month: _focusedDay.month,
      );

      if (!mounted) return;

      setState(() {
        _fastingDays = fastingDays;
        _totalFastingDays = fastingDays.length;
        widget.updateFastingDays(_totalFastingDays);
      });
    } catch (e) {
      print('Error loading fasting data from SQLite: $e');
    }
  }

  // ... (Fungsi _onDaySelected dan _toggleFastingDay tetap sama) ...
  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
      });
    }
  }

  // UPDATE: Toggle fasting day dengan database (MySQL atau SQLite)
  void _toggleFastingDay() async {
    if (_selectedDay == null) return;

    final selectedDate = DateTime.utc(
        _selectedDay!.year, _selectedDay!.month, _selectedDay!.day);

    try {
      if (_fastingDays.contains(selectedDate)) {
        // Hapus dari database
        bool success = false;

        if (_useMySQLConnection) {
          success =
              await _fastingMySQLRepo.unmarkFastingDay(_userId, selectedDate);
        } else {
          success = await _fastingService.unmarkFastingDay(
            userId: _userId,
            date: selectedDate,
          );
        }

        if (success) {
          setState(() {
            _fastingDays.remove(selectedDate);
            _totalFastingDays = _fastingDays.length;
            widget.updateFastingDays(_totalFastingDays);
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    '📅 Hari puasa dihapus ${_useMySQLConnection ? '(MySQL)' : '(SQLite)'}'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      } else {
        // Tampilkan dialog untuk pilih tipe puasa
        _showFastingTypeDialog(selectedDate);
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

  void _showFastingTypeDialog(DateTime day) {
    String selectedType = 'Sunnah';
    final TextEditingController noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.calendar_today, color: Color(0xFF2E7D32)),
              SizedBox(width: 10),
              Text('Tandai Hari Puasa'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tanggal: ${day.day}/${day.month}/${day.year}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              const Text('Jenis Puasa:', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                items: ['Sunnah', 'Wajib', 'Qadha', 'Nadzar']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedType = value ?? 'Sunnah';
                  });
                },
              ),
              const SizedBox(height: 16),
              const Text('Catatan (Opsional):', style: TextStyle(fontSize: 13)),
              const SizedBox(height: 8),
              TextField(
                controller: noteController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Contoh: Senin Kamis, Ayyamul Bidh',
                  hintStyle: const TextStyle(fontSize: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  // Simpan ke database (MySQL atau SQLite)
                  bool success = false;

                  if (_useMySQLConnection) {
                    success = await _fastingMySQLRepo.markFastingDay(
                      userId: _userId,
                      date: day,
                      fastingType: selectedType,
                      notes: noteController.text.trim().isEmpty
                          ? null
                          : noteController.text.trim(),
                    );
                  } else {
                    success = await _fastingService.markFastingDay(
                      userId: _userId,
                      date: day,
                      fastingType: selectedType,
                      notes: noteController.text.trim().isEmpty
                          ? null
                          : noteController.text.trim(),
                    );
                  }

                  if (success) {
                    // Update UI
                    setState(() {
                      _fastingDays.add(day);
                      _totalFastingDays = _fastingDays.length;
                      widget.updateFastingDays(_totalFastingDays);
                    });

                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '✅ Hari puasa ditambahkan ($selectedType) ${_useMySQLConnection ? '(MySQL)' : '(SQLite)'}',
                          ),
                          backgroundColor: const Color(0xFF2E7D32),
                          duration: const Duration(seconds: 2),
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
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender Puasa'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      // --- PERUBAHAN DIMULAI DI SINI ---
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          // <--- WIDGET DITAMBAHKAN
          child: Column(
            // <--- Column ini sekarang ada di dalam SingleChildScrollView
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Kalender
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TableCalendar(
                    firstDay: _firstDay,
                    lastDay: _lastDay,
                    focusedDay: _focusedDay,
                    calendarFormat: _calendarFormat,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    eventLoader: (day) =>
                        _fastingDays.contains(day) ? ['Puasa'] : [],
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: Colors.green[200],
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    onDaySelected: _onDaySelected,
                    onFormatChanged: (format) {
                      if (_calendarFormat != format) {
                        setState(() {
                          _calendarFormat = format;
                        });
                      }
                    },
                    onPageChanged: (focusedDay) {
                      setState(() {
                        _focusedDay = focusedDay;
                      });

                      if (_useMySQLConnection) {
                        _loadFastingDataFromMySQL();
                      } else {
                        _loadFastingDataFromSQLite();
                      }
                    },
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Tombol
              ElevatedButton.icon(
                onPressed: _toggleFastingDay,
                icon: const Icon(Icons.add),
                label: const Text('Tandai Puasa Hari Ini'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Info Puasa
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Info Puasa Sunnah',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _buildFastingInfo(
                        'Senin & Kamis',
                        'Puasa sunah yang dianjurkan',
                      ),
                      _buildFastingInfo(
                          '13,14,15 Hijriah', 'Puasa Ayyamul Bidh'),
                      _buildFastingInfo('9 & 10 Muharram', 'Puasa Asyura'),
                      _buildFastingInfo(
                          'Ramadhan', 'Puasa wajib sebulan penuh'),
                      _buildFastingInfo(
                          'Syawal', 'Puasa 6 hari di bulan Syawal'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ), // <--- PENUTUP SingleChildScrollView
      ),
      // --- PERUBAHAN SELESAI DI SINI ---
    );
  }

  Widget _buildFastingInfo(String day, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 8),
            decoration: const BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
