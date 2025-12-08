import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/qiblah_service.dart';

class QiblahPage extends StatefulWidget {
  const QiblahPage({super.key});

  @override
  State<QiblahPage> createState() => _QiblahPageState();
}

class _QiblahPageState extends State<QiblahPage>
    with SingleTickerProviderStateMixin {
  bool _hasPermission = false;
  bool _isLoading = true;
  String _errorMessage = '';
  double _qiblahDirection = 0;
  double _compassHeading = 0;
  Position? _currentPosition;
  StreamSubscription<CompassEvent>? _compassSubscription;

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
    _initQiblah();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _compassSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initQiblah() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Check location permission
      final locationStatus = await Permission.location.status;
      if (locationStatus.isDenied) {
        final result = await Permission.location.request();
        if (result.isDenied || result.isPermanentlyDenied) {
          setState(() {
            _isLoading = false;
            _errorMessage =
                'Izin lokasi diperlukan untuk menentukan arah kiblat.\nSilakan aktifkan di pengaturan aplikasi.';
          });
          return;
        }
      }

      // Check location service
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Layanan lokasi tidak aktif.\nSilakan aktifkan GPS di pengaturan perangkat.';
        });
        return;
      }

      // Get current position
      _currentPosition = await QiblahService.getCurrentPosition();

      // Calculate Qiblah direction
      _qiblahDirection = QiblahService.calculateQiblahDirection(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );

      // Start listening to compass
      _startCompassStream();

      setState(() {
        _hasPermission = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      });
    }
  }

  void _startCompassStream() {
    _compassSubscription = FlutterCompass.events?.listen((CompassEvent event) {
      if (mounted) {
        setState(() {
          _compassHeading = event.heading ?? 0;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        title: const Text('Arah Kiblat'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfoDialog,
            tooltip: 'Informasi',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _animation,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingWidget();
    }

    if (_errorMessage.isNotEmpty) {
      return _buildErrorWidget();
    }

    if (!_hasPermission || _currentPosition == null) {
      return _buildPermissionWidget();
    }

    return _buildCompassWidget();
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: 24),
          Text(
            'Mendeteksi arah kiblat...',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 24),
            Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _initQiblah,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off,
              size: 80,
              color: Colors.orangeAccent,
            ),
            const SizedBox(height: 24),
            const Text(
              'Izin Diperlukan',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Aplikasi memerlukan izin lokasi untuk menentukan arah kiblat yang akurat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _initQiblah,
              icon: const Icon(Icons.settings),
              label: const Text('Berikan Izin'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompassWidget() {
    // Hitung offset antara arah kompas dan arah kiblat
    final offset = _qiblahDirection - _compassHeading;
    final distance = QiblahService.calculateDistanceToKaaba(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 32),
          // Info Kiblat
          _buildQiblahInfo(offset, distance),
          const SizedBox(height: 48),
          // Kompas
          _buildCompass(offset),
          const SizedBox(height: 48),
          // Instruksi
          _buildInstructions(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildQiblahInfo(double offset, double distance) {
    final angle = _qiblahDirection.toInt();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2E7D32).withOpacity(0.8),
            const Color(0xFF1B5E20).withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mosque, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Text(
                'Arah Kiblat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildInfoItem('Sudut', '$angle°', Icons.explore),
              Container(
                height: 40,
                width: 1,
                color: Colors.white.withOpacity(0.3),
              ),
              _buildInfoItem(
                'Jarak',
                '${distance.toStringAsFixed(0)} km',
                Icons.social_distance,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCompass(double offset) {
    return SizedBox(
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Kompas Background dengan animasi rotasi
          Transform.rotate(
            angle: (_compassHeading * (pi / 180) * -1),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: _buildCompassCircle(),
            ),
          ),
          // Jarum Kiblat (tetap menunjuk ke arah kiblat)
          Transform.rotate(
            angle: (_qiblahDirection * (pi / 180) * -1),
            child: Container(
              width: 8,
              height: 140,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF2E7D32),
                    Colors.white,
                  ],
                ),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
          // Icon Ka'bah di tengah
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2E7D32),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Icon(
              Icons.mosque,
              color: Colors.white,
              size: 32,
            ),
          ),
          // Indicator alignment
          if (offset.abs() < 5)
            Positioned(
              top: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.white, size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Arah Tepat!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCompassCircle() {
    return CustomPaint(
      size: const Size(260, 260),
      painter: CompassPainter(),
    );
  }

  Widget _buildInstructions() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.info, color: Colors.white70, size: 20),
              SizedBox(width: 8),
              Text(
                'Cara Penggunaan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInstructionItem(
            '1',
            'Letakkan ponsel Anda pada permukaan datar',
          ),
          _buildInstructionItem(
            '2',
            'Jarum hijau akan menunjuk ke arah Ka\'bah',
          ),
          _buildInstructionItem(
            '3',
            'Putar badan Anda mengikuti arah jarum',
          ),
          _buildInstructionItem(
            '4',
            'Saat muncul "Arah Tepat!", Anda menghadap kiblat dengan benar',
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionItem(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF2E7D32),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mosque, color: Color(0xFF2E7D32)),
            SizedBox(width: 8),
            Text('Tentang Kiblat'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Kiblat adalah arah menuju Ka\'bah di Masjidil Haram, Mekah, Arab Saudi.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              const Text(
                'Koordinat Ka\'bah:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('Lintang: 21.4225° N'),
              const Text('Bujur: 39.8262° E'),
              const SizedBox(height: 12),
              if (_currentPosition != null) ...[
                const Text(
                  'Lokasi Anda:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                    'Lintang: ${_currentPosition!.latitude.toStringAsFixed(4)}°'),
                Text(
                    'Bujur: ${_currentPosition!.longitude.toStringAsFixed(4)}°'),
                const SizedBox(height: 12),
              ],
              const Text(
                'Aplikasi ini menggunakan sensor kompas dan GPS untuk menentukan arah kiblat yang akurat dari lokasi Anda saat ini.',
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

// 🎨 Custom Painter untuk menggambar kompas
class CompassPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, bgPaint);

    // Border circle
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, borderPaint);

    // Inner circle
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.85, innerPaint);

    // Degree markers
    final markerPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < 360; i += 5) {
      final angle = i * pi / 180;
      final isMainDirection = i % 90 == 0;
      final isMajorMarker = i % 30 == 0;

      double markerLength;
      double markerWidth;

      if (isMainDirection) {
        markerLength = 25;
        markerWidth = 3;
      } else if (isMajorMarker) {
        markerLength = 15;
        markerWidth = 2;
      } else {
        markerLength = 8;
        markerWidth = 1;
      }

      markerPaint.strokeWidth = markerWidth;

      final x1 = center.dx + (radius - markerLength) * cos(angle - pi / 2);
      final y1 = center.dy + (radius - markerLength) * sin(angle - pi / 2);
      final x2 = center.dx + radius * cos(angle - pi / 2);
      final y2 = center.dy + radius * sin(angle - pi / 2);

      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), markerPaint);
    }

    // Draw direction letters
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final directions = ['N', 'E', 'S', 'W'];
    final angles = [0, 90, 180, 270];

    for (int i = 0; i < directions.length; i++) {
      final angle = angles[i] * pi / 180;
      final isNorth = directions[i] == 'N';

      textPainter.text = TextSpan(
        text: directions[i],
        style: TextStyle(
          color: isNorth ? const Color(0xFF2E7D32) : Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      );

      textPainter.layout();

      final x = center.dx +
          (radius - 45) * cos(angle - pi / 2) -
          textPainter.width / 2;
      final y = center.dy +
          (radius - 45) * sin(angle - pi / 2) -
          textPainter.height / 2;

      // Draw background circle for north
      if (isNorth) {
        final bgCirclePaint = Paint()
          ..color = const Color(0xFF2E7D32)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(x + textPainter.width / 2, y + textPainter.height / 2),
          20,
          bgCirclePaint,
        );

        textPainter.text = TextSpan(
          text: directions[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        );
        textPainter.layout();
      }

      textPainter.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
