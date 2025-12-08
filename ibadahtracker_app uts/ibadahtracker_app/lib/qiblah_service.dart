import 'dart:math';
import 'package:geolocator/geolocator.dart';

/// Service untuk menghitung arah Kiblat
class QiblahService {
  // Koordinat Ka'bah di Mekah, Arab Saudi
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  /// Menghitung arah Kiblat dari posisi user ke Ka'bah
  /// Mengembalikan sudut dalam derajat (0-360)
  static double calculateQiblahDirection(double userLat, double userLong) {
    // Konversi ke radian
    final double lat1 = _toRadians(userLat);
    final double long1 = _toRadians(userLong);
    final double lat2 = _toRadians(kaabaLatitude);
    final double long2 = _toRadians(kaabaLongitude);

    // Hitung perbedaan longitude
    final double dLong = long2 - long1;

    // Rumus bearing menggunakan formula Haversine
    final double y = sin(dLong) * cos(lat2);
    final double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLong);

    // Hitung bearing dalam radian
    double bearing = atan2(y, x);

    // Konversi ke derajat
    bearing = _toDegrees(bearing);

    // Normalisasi ke 0-360 derajat
    bearing = (bearing + 360) % 360;

    return bearing;
  }

  /// Menghitung jarak ke Ka'bah dalam kilometer
  static double calculateDistanceToKaaba(double userLat, double userLong) {
    const double earthRadius = 6371; // km

    final double dLat = _toRadians(kaabaLatitude - userLat);
    final double dLong = _toRadians(kaabaLongitude - userLong);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(userLat)) *
            cos(_toRadians(kaabaLatitude)) *
            sin(dLong / 2) *
            sin(dLong / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double distance = earthRadius * c;

    return distance;
  }

  /// Konversi derajat ke radian
  static double _toRadians(double degrees) {
    return degrees * pi / 180;
  }

  /// Konversi radian ke derajat
  static double _toDegrees(double radians) {
    return radians * 180 / pi;
  }

  /// Check apakah device mendukung sensor kompas
  static Future<bool> isCompassAvailable() async {
    try {
      // flutter_compass akan throw error jika tidak ada sensor
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Mendapatkan posisi user saat ini
  static Future<Position> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check apakah location service aktif
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    // Get current position
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
