import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_time_model.dart';

class PrayerApiService {
  static const String _baseUrl = 'http://api.aladhan.com/v1';

  /// Fetches prayer times for a given city and country OR latitude and longitude
  Future<PrayerTimeModel?> getPrayerTimes({
    String? city,
    String? country,
    double? latitude,
    double? longitude,
    int method = 2,
  }) async {
    try {
      String url;
      if (latitude != null && longitude != null) {
        url = '$_baseUrl/timings?latitude=$latitude&longitude=$longitude&method=$method';
      } else {
        final cityName = city ?? 'Mecca';
        final countryName = country ?? 'Saudi Arabia';
        url = '$_baseUrl/timingsByCity?city=$cityName&country=$countryName&method=$method';
      }
      
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return PrayerTimeModel.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Gets the next prayer based on current time
  String getNextPrayer(PrayerTimeModel prayerTimes) {
    final now = DateTime.now();
    final times = prayerTimes.toMap();
    final prayerOrder = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    for (final prayer in prayerOrder) {
      final timeStr = times[prayer]!;
      final timeParts = timeStr.split(':');
      final prayerTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      if (prayerTime.isAfter(now)) {
        return prayer;
      }
    }
    return 'Fajr'; // Next day's Fajr
  }

  /// Gets the currently ongoing prayer
  String getCurrentPrayer(PrayerTimeModel prayerTimes) {
    final now = DateTime.now();
    final times = prayerTimes.toMap();
    final prayerOrder = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

    for (int i = prayerOrder.length - 1; i >= 0; i--) {
      final prayer = prayerOrder[i];
      final timeStr = times[prayer]!;
      final timeParts = timeStr.split(':');
      final prayerTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      if (prayerTime.isBefore(now)) {
        return prayer;
      }
    }
    return 'Isha'; // If before Fajr, previous day's Isha
  }

  /// Calculates countdown to next prayer
  Duration getTimeToNextPrayer(PrayerTimeModel prayerTimes, String nextPrayer) {
    final now = DateTime.now();
    final times = prayerTimes.toMap();
    final timeStr = times[nextPrayer]!;
    final timeParts = timeStr.split(':');
    var prayerTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );

    if (prayerTime.isBefore(now)) {
      prayerTime = prayerTime.add(const Duration(days: 1));
    }

    return prayerTime.difference(now);
  }
}
