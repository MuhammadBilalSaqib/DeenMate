import '../models/prayer_time_model.dart';
import '../services/prayer_api_service.dart';

class PrayerRepository {
  final PrayerApiService _service = PrayerApiService();

  /// Get prayer times for a location (City/Country or Lat/Long)
  Future<PrayerTimeModel?> getPrayerTimes({
    String? city,
    String? country,
    double? latitude,
    double? longitude,
  }) async {
    return await _service.getPrayerTimes(
      city: city,
      country: country,
      latitude: latitude,
      longitude: longitude,
    );
  }

  /// Get next prayer name
  String getNextPrayer(PrayerTimeModel prayerTimes) {
    return _service.getNextPrayer(prayerTimes);
  }

  /// Get currently ongoing prayer name
  String getCurrentPrayer(PrayerTimeModel prayerTimes) {
    return _service.getCurrentPrayer(prayerTimes);
  }

  /// Get countdown to next prayer
  Duration getTimeToNextPrayer(
    PrayerTimeModel prayerTimes,
    String nextPrayer,
  ) {
    return _service.getTimeToNextPrayer(prayerTimes, nextPrayer);
  }
}
