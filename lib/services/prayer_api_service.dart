import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../data/models/prayer_model.dart';

class PrayerApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.aladhan.com/v1',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  static const _cachedTimingsKey = 'cached_prayer_timings';
  static const _cachedLocationKey = 'cached_location';
  static const _cachedDateKey = 'cached_prayer_date';

  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services are disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
  }

  Future<String> getLocationName(double lat, double lon) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return '${place.locality ?? place.subAdministrativeArea ?? ''}, ${place.country ?? ''}';
      }
    } catch (_) {}
    return '$lat, $lon';
  }

  Future<PrayerTimesModel> fetchPrayerTimes({
    required double latitude,
    required double longitude,
    int method = 2,
  }) async {
    final today = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final cachedDate = prefs.getString(_cachedDateKey);
    final todayStr = '${today.year}-${today.month}-${today.day}';

    // Return cache if same day
    if (cachedDate == todayStr) {
      final cachedTimings = prefs.getString(_cachedTimingsKey);
      final cachedLocation = prefs.getString(_cachedLocationKey);
      if (cachedTimings != null && cachedLocation != null) {
        return PrayerTimesModel.fromApiResponse(
          Map<String, dynamic>.from(json.decode(cachedTimings)),
          cachedLocation,
          today,
        );
      }
    }

    final response = await _dio.get(
      '/timings',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'method': method,
      },
    );

    if (response.statusCode == 200) {
      final timings = response.data['data']['timings'] as Map<String, dynamic>;
      final locationName = await getLocationName(latitude, longitude);

      // Cache the result
      await prefs.setString(_cachedTimingsKey, json.encode(timings));
      await prefs.setString(_cachedLocationKey, locationName);
      await prefs.setString(_cachedDateKey, todayStr);

      return PrayerTimesModel.fromApiResponse(timings, locationName, today);
    }

    throw Exception('Failed to fetch prayer times');
  }

  Future<PrayerTimesModel> fetchWithLocation({int method = 2}) async {
    final position = await getCurrentPosition();
    return fetchPrayerTimes(
      latitude: position.latitude,
      longitude: position.longitude,
      method: method,
    );
  }

  void clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedTimingsKey);
    await prefs.remove(_cachedLocationKey);
    await prefs.remove(_cachedDateKey);
  }
}
