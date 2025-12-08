import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';

class LocationInfo {
  final double latitude;
  final double longitude;
  final String label;
  final bool isFallback;

  const LocationInfo({
    required this.latitude,
    required this.longitude,
    required this.label,
    this.isFallback = false,
  });

  factory LocationInfo.fallback() => const LocationInfo(
        latitude: -6.2088, // Jakarta
        longitude: 106.8456,
        label: 'Jakarta, Indonesia',
        isFallback: true,
      );
}

class LocationService {
  static Future<LocationInfo> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationInfo.fallback();
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return LocationInfo.fallback();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return LocationInfo.fallback();
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final label = await _resolvePlaceLabel(
        position.latitude,
        position.longitude,
      );

      return LocationInfo(
        latitude: position.latitude,
        longitude: position.longitude,
        label: label,
      );
    } catch (e) {
      return LocationInfo.fallback();
    }
  }

  static Future<String> _resolvePlaceLabel(
    double latitude,
    double longitude,
  ) async {
    const coordinateLabelDigits = 2;
    final coordinateLabel =
        'Lat ${latitude.toStringAsFixed(coordinateLabelDigits)}, '
        'Lon ${longitude.toStringAsFixed(coordinateLabelDigits)}';

    try {
      final placemarks = await geocoding.placemarkFromCoordinates(
        latitude,
        longitude,
        localeIdentifier: 'id_ID',
      );

      if (placemarks.isEmpty) {
        return coordinateLabel;
      }

      final placemark = placemarks.first;

      final city = _coalesce([
        placemark.locality,
        placemark.subAdministrativeArea,
        placemark.subLocality,
      ]);
      final region = _coalesce([
        placemark.administrativeArea,
        placemark.country,
      ]);

      final pieces = [city, region]
          .whereType<String>()
          .map((value) => value.trim())
          .where((value) => value.isNotEmpty)
          .toList();

      if (pieces.isEmpty) {
        return coordinateLabel;
      }

      return pieces.join(', ');
    } catch (_) {
      return coordinateLabel;
    }
  }

  static String? _coalesce(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value;
      }
    }
    return null;
  }
}
