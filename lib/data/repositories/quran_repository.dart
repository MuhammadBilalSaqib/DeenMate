import '../services/quran_api_service.dart';

class QuranRepository {
  final QuranApiService _service = QuranApiService();

  /// Get Ayah of the Day
  Future<Map<String, dynamic>?> getAyahOfTheDay() async {
    return await _service.getAyahOfTheDay();
  }

  /// Get specific Ayah
  Future<Map<String, dynamic>?> getAyah(int ayahNumber) async {
    return await _service.getAyah(ayahNumber);
  }

  /// Get Surah by number
  Future<Map<String, dynamic>?> getSurah(int surahNumber) async {
    return await _service.getSurah(surahNumber);
  }

  /// Get all Surahs
  Future<List<dynamic>?> getAllSurahs() async {
    return await _service.getAllSurahs();
  }

  /// Get verses from a Surah for reading
  Future<List<Map<String, dynamic>>?> getSurahVerses(
    int surahNumber, {
    int startAyah = 1,
    int endAyah = 10,
  }) async {
    return await _service.getSurahVerses(
      surahNumber,
      startAyah: startAyah,
      endAyah: endAyah,
    );
  }
}
