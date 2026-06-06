import 'package:flutter/material.dart';
import '../main_nav/main_navigation_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../../data/repositories/quran_repository.dart';
import '../../data/repositories/prayer_repository.dart';
import '../../data/models/prayer_time_model.dart';
import '../quran/quran_screen.dart';
import '../dhikr/dhikr_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  final PrayerRepository _prayerRepo = PrayerRepository();
  
  Position? _currentPosition;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    setState(() => _isLoadingLocation = true);

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoadingLocation = false);
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _isLoadingLocation = false);
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        setState(() => _isLoadingLocation = false);
        return;
      } 

      Position position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _currentPosition = position;
          _isLoadingLocation = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getAyahOfTheDay() async {
    try {
      return await _quranRepo.getAyahOfTheDay();
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPrayerTimes() async {
    try {
      final prayerTimes = await _prayerRepo.getPrayerTimes(
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
      );
      
      if (prayerTimes != null) {
        final nextPrayer = _prayerRepo.getNextPrayer(prayerTimes);
        final currentPrayer = _prayerRepo.getCurrentPrayer(prayerTimes);
        final timeToNext = _prayerRepo.getTimeToNextPrayer(prayerTimes, nextPrayer);
        
        return {
          'prayerTimes': prayerTimes,
          'nextPrayer': nextPrayer,
          'currentPrayer': currentPrayer,
          'timeToNext': timeToNext,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 14),

              // Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 48),
                  const Text(
                    "DeenMate",
                    style: TextStyle(
                      color: Color(0xFFE7C44D),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white, size: 24),
                    onPressed: () {
                      _showNotificationsBottomSheet(context);
                    },
                  ),
                ],
              ),

              const SizedBox(height: 18),

              const Text(
                "AS-SALAAM ALAIKUM",
                style: TextStyle(
                  color: Color(0xFF8A8A8A),
                  fontSize: 10,
                  letterSpacing: 1.2,
                ),
              ),

              const SizedBox(height: 6),

              FutureBuilder<Map<String, dynamic>?>(
                future: getUserData(),
                builder: (context, snapshot) {
                  final userName = snapshot.data?['name'] ?? 'User';
                  return Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              // Prayer Card
              FutureBuilder<Map<String, dynamic>?>(
                future: getPrayerTimes(),
                builder: (context, snapshot) {
                  String nextPrayerName = "---";
                  String currentPrayerName = "";
                  String nextPrayerTime = "00:00:00";
                  Map<String, String> prayerTimesMap = {
                    'Fajr': '--:--',
                    'Dhuhr': '--:--',
                    'Asr': '--:--',
                    'Maghrib': '--:--',
                    'Isha': '--:--',
                  };

                  if (snapshot.hasData && snapshot.data != null) {
                    final data = snapshot.data!;
                    final prayerModel = data['prayerTimes'] as PrayerTimeModel;
                    nextPrayerName = data['nextPrayer'];
                    currentPrayerName = data['currentPrayer'] ?? "";
                    final timeToNext = data['timeToNext'] as Duration;
                    nextPrayerTime =
                        "${timeToNext.inHours.toString().padLeft(2, '0')}:${(timeToNext.inMinutes % 60).toString().padLeft(2, '0')}:${(timeToNext.inSeconds % 60).toString().padLeft(2, '0')}";
                    prayerTimesMap = prayerModel.toMap();
                  }

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111215),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "NEXT PRAYER",
                              style: TextStyle(
                                color: Color(0xFF8A8A8A),
                                fontSize: 10,
                              ),
                            ),
                            if (_currentPosition == null && !_isLoadingLocation)
                              const Text(
                                "Using Default (Mecca)",
                                style: TextStyle(color: Colors.white24, fontSize: 8),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              nextPrayerName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              nextPrayerTime,
                              style: const TextStyle(
                                color: Color(0xFFE7C44D),
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            PrayerItem("Fajr", prayerTimesMap['Fajr']!, 
                              isActive: currentPrayerName == "Fajr"),
                            PrayerItem("Dhuhr", prayerTimesMap['Dhuhr']!, 
                              isActive: currentPrayerName == "Dhuhr"),
                            PrayerItem("Asr", prayerTimesMap['Asr']!, 
                              isActive: currentPrayerName == "Asr"),
                            PrayerItem("Maghrib", prayerTimesMap['Maghrib']!, 
                              isActive: currentPrayerName == "Maghrib"),
                            PrayerItem("Isha", prayerTimesMap['Isha']!, 
                              isActive: currentPrayerName == "Isha"),
                          ],
                        )
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              // Ayah Card
              FutureBuilder<Map<String, dynamic>?>(
                future: getAyahOfTheDay(),
                builder: (context, snapshot) {
                  String ayahText = "Loading...";
                  String translation = "...";

                  if (snapshot.hasData && snapshot.data != null) {
                    final data = snapshot.data!;
                    ayahText = data['text'] ?? "";
                    translation = data['translation']?['text'] ?? "";
                  }

                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDEBE6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "AYAH OF THE DAY",
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          ayahText,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontFamily: 'Amiri', // Assuming you might have a nice Arabic font
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          translation,
                          style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),

              // Spotlight Banner
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  image: const DecorationImage(
                    image: AssetImage("assets/images/home.png"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.7),
                        Colors.transparent
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "The 30-Day Tahajjud Awakening",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE7C44D),
                            foregroundColor: Colors.black,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            MainNavigationScreen.of(context)?.changePage(1);
                          },
                          child: const Text(
                            "START CHALLENGE",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: FeatureCard(
                      title: "Al-Qur'an",
                      subtitle: "READ QURAN",
                      icon: Icons.menu_book,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const QuranScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FeatureCard(
                      title: "Daily Dhikr",
                      subtitle: "TASBIH COUNTER",
                      icon: Icons.favorite_border,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DhikrScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF111215),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Spiritual Reminders",
                    style: TextStyle(
                      color: Color(0xFFE7C44D),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white54, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _notificationItem(
                Icons.local_fire_department,
                "Streak Warning",
                "You haven't completed your daily challenge yet. Complete it soon to keep your streak alive!",
                Colors.orange,
              ),
              _notificationItem(
                Icons.mosque,
                "Prayer Time",
                "It's almost time for the next prayer. Take a moment to connect with Allah.",
                const Color(0xFFE7C44D),
              ),
              _notificationItem(
                Icons.warning_amber_rounded,
                "Don't lose progress!",
                "If you miss today, your 15-day streak will reset to Day 1. Stay consistent!",
                Colors.redAccent,
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _notificationItem(IconData icon, String title, String subtitle, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PrayerItem extends StatelessWidget {
  final String name;
  final String time;
  final bool isActive;

  const PrayerItem(this.name, this.time, {this.isActive = false, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          name,
          style: TextStyle(
            color: isActive ? const Color(0xFFE7C44D) : Colors.white70,
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFE7C44D) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isActive ? null : Border.all(color: Colors.white10),
          ),
          child: Text(
            time,
            style: TextStyle(
              color: isActive ? Colors.black : Colors.white,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

class FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  const FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 80,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF111215),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE7C44D)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                  Text(subtitle,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
