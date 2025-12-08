import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

class PrayerTimePayload {
  final Map<String, String> times;
  final bool fromCache;

  const PrayerTimePayload({
    required this.times,
    required this.fromCache,
  });
}

class PrayerTimeRepository {
  PrayerTimeRepository._();

  static const _cacheKey = 'cached_prayer_times';
  static const _locationDelta = 0.25; // roughly ~25km radius

  static Future<PrayerTimePayload> getPrayerTimes({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  }) async {
    final todayKey = _todayKey();
    final cached = await _loadCache();

    if (!forceRefresh &&
        cached != null &&
        cached['date'] == todayKey &&
        _isWithinRange(cached['lat'], cached['lon'], latitude, longitude)) {
      final cachedTimes = Map<String, String>.from(cached['prayerTimes']);
      return PrayerTimePayload(times: cachedTimes, fromCache: true);
    }

    final freshTimes = await ApiService.getPrayerTimes(
      latitude: latitude,
      longitude: longitude,
    );

    await _saveCache(todayKey, latitude, longitude, freshTimes);
    return PrayerTimePayload(times: freshTimes, fromCache: false);
  }

  static Future<Map<String, dynamic>?> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return null;

    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveCache(
    String date,
    double latitude,
    double longitude,
    Map<String, String> times,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode({
      'date': date,
      'lat': latitude,
      'lon': longitude,
      'prayerTimes': times,
    });

    await prefs.setString(_cacheKey, payload);
  }

  static String _todayKey() {
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }

  static bool _isWithinRange(
    Object? cachedLat,
    Object? cachedLon,
    double currentLat,
    double currentLon,
  ) {
    if (cachedLat is! num || cachedLon is! num) return false;
    final latDelta = (cachedLat - currentLat).abs();
    final lonDelta = (cachedLon - currentLon).abs();
    return latDelta <= _locationDelta && lonDelta <= _locationDelta;
  }
}
