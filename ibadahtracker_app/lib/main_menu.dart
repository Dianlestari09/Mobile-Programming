import 'package:flutter/material.dart';
import 'pages/profile_page.dart';
import 'pages/puasa_page.dart';
import 'pages/quran_page.dart';
import 'pages/qiblah_page.dart';
import 'services/api_service.dart';
import 'services/location_service.dart';
import 'repositories/prayer_time_repository.dart';
import 'services/prayer_service.dart';
import 'services/mysql_service.dart';
import 'repositories/prayer_mysql_repository.dart';

class MainMenu extends StatefulWidget {
  final String userName;
  final int userId;

  const MainMenu({
    super.key,
    required this.userName,
    this.userId = 1, // Default userId jika tidak diberikan
  });

  @override
  State<MainMenu> createState() => _MainMenuState();
}

class _MainMenuState extends State<MainMenu> with TickerProviderStateMixin {
  // userId dari parameter widget
  late final int _userId;

  final PrayerService _prayerService = PrayerService();
  final MySQLService _mysqlService = MySQLService.instance;
  final PrayerMySQLRepository _prayerMySQLRepo = PrayerMySQLRepository();
  bool _useMySQLConnection =
      false; // Flag untuk menentukan database yang digunakan

  Map<String, Map<String, dynamic>> prayerStatus = {
    'Shubuh': {'status': false, 'note': ''},
    'Dzuhur': {'status': false, 'note': ''},
    'Ashar': {'status': false, 'note': ''},
    'Maghrib': {'status': false, 'note': ''},
    'Isya': {'status': false, 'note': ''},
  };

  Map<String, String> prayerTimes = {
    'Shubuh': '04:30',
    'Dzuhur': '12:15',
    'Ashar': '15:30',
    'Maghrib': '18:00',
    'Isya': '19:20',
  };

  int fastingDays = 0;
  bool _isLoading = true;
  final Future<Map<String, dynamic>> _dailyVerse =
      QuranApiService.getDailyVerse();
  LocationInfo? _currentLocation;
  String? _lastUpdatedLabel;
  bool _usingCachedTimes = false;

  // Kita menggunakan Set<int> agar setiap nomor surah hanya tersimpan satu kali (unik)
  final Set<int> _readSurahNumbers = {};
  // --- BATAS PERUBAHAN 1 ---

  // 🎬 ANIMASI: Controllers untuk animasi
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize userId dari widget parameter
    _userId = widget.userId;

    // Inisialisasi Animation Controllers
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Setup animations
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
        );

    // Start animations
    _fadeController.forward();
    _slideController.forward();

    _initializeDatabase();
    _loadPrayerTimes();
  }

  Future<void> _initializeDatabase() async {
    try {
      // Test MySQL connection
      final isConnected = await _mysqlService.testConnection();

      setState(() {
        _useMySQLConnection = isConnected;
      });

      if (isConnected) {
        print('✅ MySQL Connected - Using MySQL database');
        await _loadPrayerStatusFromMySQL();
      } else {
        print('⚠️ MySQL Failed - Using SQLite fallback');
        await _loadPrayerStatusFromSQLite();
      }
    } catch (e) {
      print('❌ Database initialization error: $e');
      setState(() {
        _useMySQLConnection = false;
      });
      await _loadPrayerStatusFromSQLite();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _mysqlService.disconnect();
    super.dispose();
  }

  Future<void> _loadPrayerStatusFromMySQL() async {
    try {
      final today = DateTime.now();
      final prayers = await _prayerMySQLRepo.getPrayersByDate(_userId, today);

      if (!mounted) return;

      // Convert List<Prayer> to Map
      final Map<String, Map<String, dynamic>> statusMap = {
        'Shubuh': {'status': false, 'note': ''},
        'Dzuhur': {'status': false, 'note': ''},
        'Ashar': {'status': false, 'note': ''},
        'Maghrib': {'status': false, 'note': ''},
        'Isya': {'status': false, 'note': ''},
      };

      for (var prayer in prayers) {
        if (statusMap.containsKey(prayer.prayerName)) {
          statusMap[prayer.prayerName] = {
            'status': prayer.isCompleted,
            'note': prayer.notes ?? '',
          };
        }
      }

      setState(() {
        prayerStatus = statusMap;
      });
    } catch (e) {
      print('Error loading prayer status from MySQL: $e');
    }
  }

  Future<void> _loadPrayerStatusFromSQLite() async {
    try {
      final today = DateTime.now();
      final status = await _prayerService.getPrayerStatusForDate(
        userId: _userId,
        date: today,
      );

      if (!mounted) return;

      setState(() {
        prayerStatus = status;
      });
    } catch (e) {
      print('Error loading prayer status from SQLite: $e');
    }
  }

  Future<void> _loadPrayerTimes({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
    });

    final location = await LocationService.getCurrentLocation();
    final payload = await PrayerTimeRepository.getPrayerTimes(
      latitude: location.latitude,
      longitude: location.longitude,
      forceRefresh: forceRefresh,
    );

    if (!mounted) return;

    setState(() {
      _currentLocation = location;
      prayerTimes = payload.times;
      _usingCachedTimes = payload.fromCache;
      _lastUpdatedLabel = _formatTimestamp(DateTime.now());
      _isLoading = false;
    });
  }

  String _formatTimestamp(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String get _locationLabel {
    if (_currentLocation == null) {
      return 'Menentukan lokasi...';
    }
    final suffix = _currentLocation!.isFallback ? ' (default)' : '';
    return '${_currentLocation!.label}$suffix';
  }

  // (Fungsi _showPrayerDialog tetap sama, tidak perlu diubah)
  Future<void> _showPrayerDialog(String prayerName) async {
    final TextEditingController noteController = TextEditingController(
      text: prayerStatus[prayerName]!['note'],
    );
    bool? dialogStatus = prayerStatus[prayerName]!['status'];

    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Catatan Sholat $prayerName'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile<bool>(
                      title: const Text('Selesai'),
                      value: true,
                      groupValue: dialogStatus,
                      onChanged: (value) {
                        setDialogState(() {
                          dialogStatus = value;
                        });
                      },
                    ),
                    RadioListTile<bool>(
                      title: const Text('Tidak'),
                      value: false,
                      groupValue: dialogStatus,
                      onChanged: (value) {
                        setDialogState(() {
                          dialogStatus = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        hintText:
                            'Misal: Tepat waktu, di masjid, ada hambatan...',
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
                    // UBAH: Simpan ke database (MySQL atau SQLite)
                    try {
                      final today = DateTime.now();
                      bool success = false;

                      if (_useMySQLConnection) {
                        // Simpan ke MySQL
                        success = await _prayerMySQLRepo.savePrayer(
                          userId: _userId,
                          date: today,
                          prayerName: prayerName,
                          isCompleted: dialogStatus ?? false,
                          notes: noteController.text.trim().isEmpty
                              ? null
                              : noteController.text.trim(),
                          prayerTime: prayerTimes[prayerName],
                          location: _currentLocation?.label,
                        );
                      } else {
                        // Fallback ke SQLite
                        success = await _prayerService.savePrayerStatus(
                          userId: _userId,
                          date: today,
                          prayerName: prayerName,
                          isCompleted: dialogStatus ?? false,
                          notes: noteController.text.trim().isEmpty
                              ? null
                              : noteController.text.trim(),
                          prayerTime: prayerTimes[prayerName],
                          location: _currentLocation?.label,
                        );
                      }

                      if (success) {
                        // Update UI
                        setState(() {
                          prayerStatus[prayerName]!['status'] =
                              dialogStatus ?? false;
                          prayerStatus[prayerName]!['note'] = noteController
                              .text
                              .trim();
                        });

                        if (mounted) {
                          Navigator.pop(context);

                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                dialogStatus ?? false
                                    ? '✅ Sholat $prayerName berhasil ditandai ${_useMySQLConnection ? '(MySQL)' : '(SQLite)'}'
                                    : '📝 Status sholat $prayerName diperbarui ${_useMySQLConnection ? '(MySQL)' : '(SQLite)'}',
                              ),
                              backgroundColor: const Color(0xFF2E7D32),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      } else {
                        throw Exception('Gagal menyimpan ke database');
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

  void _navigateToProfile() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => ProfilePage(
          userName: widget.userName,
          userId: _userId,
          prayerStatus: prayerStatus,
          fastingDays: fastingDays,
          readSurahCount: _readSurahNumbers.length,
          updateFastingDays: (days) {
            setState(() {
              fastingDays = days;
            });
          },
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToQuran() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => QuranPage(
          onSurahRead: (surahNumber) {
            setState(() {
              _readSurahNumbers.add(surahNumber);
            });
          },
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToPuasa() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => PuasaPage(
          userId: _userId,
          updateFastingDays: (days) {
            setState(() {
              fastingDays = days;
            });
          },
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _navigateToQiblah() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const QiblahPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(
            position: offsetAnimation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1.0).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Hi, ${widget.userName}'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: _navigateToProfile,
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAnimatedPrayerTimesHeader(),
                const SizedBox(height: 16),
                _buildAnimatedPrayerGrid(),
                const SizedBox(height: 16),
                _buildAnimatedMenuButtons(),
                const SizedBox(height: 16),
                _buildAnimatedDailyVerseCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🎬 ANIMATED: Prayer Times Header dengan animasi
  Widget _buildAnimatedPrayerTimesHeader() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(opacity: value, child: _buildPrayerTimesHeader()),
        );
      },
    );
  }

  // (Fungsi _buildPrayerTimesHeader tetap sama)
  Widget _buildPrayerTimesHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D32),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _isLoading
          ? const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_pin,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _locationLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: _isLoading
                          ? null
                          : () => _loadPrayerTimes(forceRefresh: true),
                      tooltip: 'Muat ulang jadwal sholat',
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _usingCachedTimes
                      ? 'Menampilkan jadwal dari cache hari ini'
                      : 'Jadwal diperbarui ${_lastUpdatedLabel ?? '-'}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: prayerTimes.entries
                      .map(
                        (entry) => Column(
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              entry.value,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
    );
  }

  // 🎬 ANIMATED: Prayer Grid dengan staggered animation
  Widget _buildAnimatedPrayerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: prayerStatus.length,
      itemBuilder: (context, index) {
        String prayerName = prayerStatus.keys.elementAt(index);
        bool isDone = prayerStatus[prayerName]!['status'];
        String note = prayerStatus[prayerName]!['note'];

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 400 + (index * 100)),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            // Clamp value untuk mencegah nilai di luar range 0.0-1.0
            final clampedValue = value.clamp(0.0, 1.0);
            return Transform.scale(
              scale: clampedValue,
              child: Opacity(
                opacity: clampedValue,
                child: _buildPrayerCard(prayerName, isDone, note),
              ),
            );
          },
        );
      },
    );
  }

  // Helper untuk card sholat
  Widget _buildPrayerCard(String prayerName, bool isDone, String note) {
    return GestureDetector(
      onTap: () => _showPrayerDialog(prayerName),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: Card(
          elevation: 2,
          color: isDone ? const Color(0xFF2E7D32) : Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    isDone ? Icons.check_circle : Icons.radio_button_unchecked,
                    key: ValueKey(isDone),
                    color: isDone ? Colors.white : Colors.grey[400],
                    size: 24,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  prayerName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDone ? Colors.white : Colors.black,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (note.isNotEmpty)
                  Icon(
                    Icons.note_alt,
                    size: 10,
                    color: isDone ? Colors.white70 : Colors.grey,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🎬 ANIMATED: Menu Buttons dengan animasi
  Widget _buildAnimatedMenuButtons() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(opacity: value, child: _buildMenuButtons()),
        );
      },
    );
  }

  // (Fungsi _buildMenuButtons tetap sama)
  Widget _buildMenuButtons() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildMenuButton(Icons.book, 'Al-Quran', _navigateToQuran),
            _buildMenuButton(Icons.calendar_month, 'Puasa', _navigateToPuasa),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildMenuButton(Icons.explore, 'Arah Kiblat', _navigateToQiblah),
          ],
        ),
      ],
    );
  }

  // (Fungsi _buildMenuButton tetap sama)
  Widget _buildMenuButton(IconData icon, String label, VoidCallback onPressed) {
    return Expanded(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1.0, end: 1.0),
        duration: const Duration(milliseconds: 150),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: Card(
              elevation: 2,
              child: InkWell(
                onTap: onPressed,
                onTapDown: (_) {
                  // Trigger scale down animation
                },
                onTapUp: (_) {
                  // Trigger scale up animation
                },
                borderRadius: BorderRadius.circular(4),
                splashColor: const Color(0xFF2E7D32).withOpacity(0.3),
                highlightColor: const Color(0xFF2E7D32).withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(
                            scale: value,
                            child: Icon(
                              icon,
                              size: 30,
                              color: const Color(0xFF2E7D32),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // 🎬 ANIMATED: Daily Verse Card dengan animasi
  Widget _buildAnimatedDailyVerseCard() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(opacity: value, child: _buildDailyVerseCard()),
        );
      },
    );
  }

  // (Fungsi _buildDailyVerseCard tetap sama)
  Widget _buildDailyVerseCard() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _dailyVerse,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final verse =
            snapshot.data ??
            {
              'text': 'Dengan nama Allah Yang Maha Pengasih, Maha Penyayang',
              'surah': 'Al-Fatihah',
              'number': 1,
            };

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: Column(
            children: [
              const Icon(Icons.lightbulb, color: Colors.green, size: 30),
              const SizedBox(height: 8),
              Text(
                '\"${verse['text']}\"',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'QS. ${verse['surah']}:${verse['number']}',
                style: const TextStyle(fontSize: 12, color: Colors.green),
              ),
            ],
          ),
        );
      },
    );
  }
}
