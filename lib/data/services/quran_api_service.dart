import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;

class QuranApiService {
  static const String _baseUrl = 'https://api.alquran.cloud/v1';

  /// Fetches a specific Ayah (verse) by number
  Future<Map<String, dynamic>?> getAyah(int ayahNumber) async {
    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/ayah/$ayahNumber/editions/quran-uthmani,en.sahih'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // The API returns an array of editions when multiple are requested
        final editions = data['data'] as List;
        
        // Edition 0: Arabic, Edition 1: English Translation
        final arabicData = editions[0];
        final englishData = editions[1];

        return {
          'text': arabicData['text'],
          'translation': {'text': englishData['text']},
          'surah': arabicData['surah'],
          'numberInSurah': arabicData['numberInSurah'],
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Fetches Ayah of the Day (changes every day)
  Future<Map<String, dynamic>?> getAyahOfTheDay() async {
    final now = DateTime.now();
    // Create a seed based on Year, Month, and Day so it's consistent for 24h
    final seed = now.year * 10000 + now.month * 100 + now.day;
    final random = Random(seed);
    
    // Total Ayahs in Quran is 6236
    final randomAyahNumber = random.nextInt(6236) + 1;
    
    return await getAyah(randomAyahNumber);
  }

  /// Fetches a specific Surah by number
  Future<Map<String, dynamic>?> getSurah(int surahNumber) async {
    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/surah/$surahNumber'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Fetches all Surahs list
  Future<List<dynamic>?> getAllSurahs() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/surah'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Fetches specific verses from a Surah for reading challenge
  Future<List<Map<String, dynamic>>?> getSurahVerses(
    int surahNumber, {
    int startAyah = 1,
    int endAyah = 10,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/surah/$surahNumber'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final ayahs = data['data']['ayahs'] as List;
        return ayahs
            .where((a) =>
                a['numberInSurah'] >= startAyah &&
                a['numberInSurah'] <= endAyah)
            .map((a) => a as Map<String, dynamic>)
            .toList();
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
