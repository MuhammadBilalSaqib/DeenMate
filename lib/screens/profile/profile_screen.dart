import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/profile_service.dart';
import '../../services/challenge_service.dart';
import '../../models/challenge_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final ChallengeService _challengeService = ChallengeService();

  bool _isLoading = true;
  bool _isUploadingImage = false;

  Map<String, dynamic>? _profile;
  int _totalDays = 0;
  int _bestStreak = 0;
  int _completedChallenges = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final profile = await _profileService.loadProfile();
    final challengeStats = await _loadChallengeStats();
    if (mounted) {
      setState(() {
        _profile = profile;
        _totalDays = challengeStats.$1;
        _bestStreak = challengeStats.$2;
        _completedChallenges = challengeStats.$3;
        _isLoading = false;
      });
    }
  }

  Future<(int, int, int)> _loadChallengeStats() async {
    int totalDays = 0, bestStreak = 0, completed = 0;
    for (final def in allChallenges) {
      final c = await _challengeService.getChallengeById(def.id);
      if (c == null) continue;
      final isCompleted = (c['isChallengeCompleted'] as int) == 1;
      final streak = c['streak'] as int;
      if (isCompleted) {
        completed++;
        totalDays += c['totalDays'] as int;
      } else {
        totalDays += ((c['currentDay'] as int) - 1).clamp(0, 15);
      }
      if (streak > bestStreak) bestStreak = streak;
    }
    return (totalDays, bestStreak, completed);
  }

  String get _uid =>
      FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _editName() async {
    final controller = TextEditingController(
        text: _profile?['name'] ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111215),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Name',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Your name',
            hintStyle: const TextStyle(color: Colors.white38),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFFE7C44D)),
            ),
            filled: true,
            fillColor: const Color(0xFF1A1A1E),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE7C44D),
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () =>
                Navigator.pop(ctx, controller.text.trim()),
            child: const Text('SAVE',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && result != _profile?['name']) {
      await _profileService.updateName(_uid, result);
      if (mounted) setState(() => _profile?['name'] = result);
    }
  }

  Future<void> _changePhoto() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked == null) return;

    setState(() => _isUploadingImage = true);
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$_uid.jpg');

      await ref.putFile(File(picked.path));
      final url = await ref.getDownloadURL();

      await _profileService.updateProfileImageUrl(_uid, url);
      if (mounted) {
        setState(() => _profile?['profileImageUrl'] = url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: const Color(0xFF1A1A1E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _toggleSetting(String key, bool value) async {
    await _profileService.updateSetting(_uid, key, value);
    if (mounted) setState(() => _profile?[key] = value ? 1 : 0);
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111215),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out',
            style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to sign out?',
          style: TextStyle(color: Colors.white60),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('SIGN OUT',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _profileService.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    try {
      await _profileService.sendPasswordReset();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset email sent. Check your inbox.'),
            backgroundColor: Color(0xFF1A1A1E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: const Color(0xFF1A1A1E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _levelTitle(int days, int completed) {
    if (completed >= 6) return 'Master of Deen';
    if (days >= 60) return 'The Champion';
    if (days >= 45) return 'Spiritual Warrior';
    if (days >= 30) return 'The Devoted';
    if (days >= 15) return 'The Committed';
    if (days >= 7) return 'The Consistent';
    if (days >= 1) return 'The Beginner';
    return 'The Seeker';
  }

  String _joinedDate(String? raw) {
    if (raw == null || raw.isEmpty) return 'Recently';
    try {
      final dt = DateTime.parse(raw);
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dt.month - 1]} ${dt.year}';
    } catch (_) {
      return 'Recently';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF06070A),
        body: Center(
            child: CircularProgressIndicator(color: Color(0xFFE7C44D))),
      );
    }

    final p = _profile ?? {};
    final name = p['name']?.toString() ?? 'User';
    final email = p['email']?.toString() ?? '';
    final imageUrl = p['profileImageUrl']?.toString() ?? '';
    final joinedAt = p['joinedAt']?.toString();
    final prayerNotif = (p['prayerNotifications'] as int? ?? 1) == 1;
    final challengeReminders =
        (p['challengeReminders'] as int? ?? 1) == 1;
    final needsSync = (p['needsSync'] as int? ?? 0) == 1;
    final level = _levelTitle(_totalDays, _completedChallenges);

    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFFE7C44D),
          backgroundColor: const Color(0xFF111215),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TopBar(needsSync: needsSync),
                const SizedBox(height: 26),
                Center(
                  child: Column(
                    children: [
                      _Avatar(
                        imageUrl: imageUrl,
                        isUploading: _isUploadingImage,
                        onTap: _changePhoto,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _editName,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7C44D)
                                    .withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                color: Color(0xFFE7C44D),
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        email,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7C44D).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFE7C44D)
                                  .withOpacity(0.3)),
                        ),
                        child: Text(
                          level.toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFFE7C44D),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: const Color(0xFFFF6B35),
                        value: '$_bestStreak',
                        label: 'BEST STREAK',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.check_circle_rounded,
                        iconColor: const Color(0xFF4CAF50),
                        value: '$_totalDays',
                        label: 'DAYS DONE',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.emoji_events_rounded,
                        iconColor: const Color(0xFFE7C44D),
                        value: '$_completedChallenges/6',
                        label: 'COMPLETED',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                const _SectionTitle('PROFILE INFO'),
                const SizedBox(height: 10),
                _Card(children: [
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    title: 'Full Name',
                    value: name,
                    onTap: _editName,
                  ),
                  _InfoRow(
                    icon: Icons.email_outlined,
                    title: 'Email',
                    value: email,
                  ),
                  _InfoRow(
                    icon: Icons.calendar_month_outlined,
                    title: 'Member Since',
                    value: _joinedDate(joinedAt),
                  ),
                  _InfoRow(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Level',
                    value: level,
                  ),
                ]),
                const SizedBox(height: 22),
                const _SectionTitle('APP SETTINGS'),
                const SizedBox(height: 10),
                _Card(children: [
                  _SwitchRow(
                    icon: Icons.notifications_active_outlined,
                    title: 'Prayer Notifications',
                    subtitle: 'Receive prayer time reminders',
                    value: prayerNotif,
                    onChanged: (v) =>
                        _toggleSetting('prayerNotifications', v),
                  ),
                  _SwitchRow(
                    icon: Icons.flag_outlined,
                    title: 'Challenge Reminders',
                    subtitle: 'Daily challenge reminder alerts',
                    value: challengeReminders,
                    onChanged: (v) =>
                        _toggleSetting('challengeReminders', v),
                  ),
                ]),
                const SizedBox(height: 22),
                const _SectionTitle('ACCOUNT'),
                const SizedBox(height: 10),
                _Card(children: [
                  _ActionRow(
                    icon: Icons.lock_reset_rounded,
                    title: 'Change Password',
                    subtitle: 'Send reset link to your email',
                    onTap: _sendPasswordReset,
                  ),
                  _ActionRow(
                    icon: Icons.logout_rounded,
                    title: 'Sign Out',
                    danger: true,
                    onTap: _signOut,
                  ),
                ]),
                const SizedBox(height: 16),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        needsSync
                            ? Icons.cloud_off_rounded
                            : Icons.cloud_done_rounded,
                        size: 13,
                        color: needsSync
                            ? Colors.orange
                            : Colors.green.withOpacity(0.7),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        needsSync
                            ? 'Pending sync — will upload when connected'
                            : 'Synced with cloud',
                        style: TextStyle(
                          color: needsSync
                              ? Colors.orange.withOpacity(0.8)
                              : Colors.white24,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final bool needsSync;
  const _TopBar({required this.needsSync});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 20),
        const Text(
          'DeenMate',
          style: TextStyle(
            color: Color(0xFFE7C44D),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        Stack(
          children: [
            const Icon(Icons.notifications_none_rounded,
                color: Colors.white, size: 20),
            if (needsSync)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final String imageUrl;
  final bool isUploading;
  final VoidCallback onTap;

  const _Avatar({
    required this.imageUrl,
    required this.isUploading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 108,
          height: 108,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFE7C44D),
            borderRadius: BorderRadius.circular(18),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: isUploading
                ? const ColoredBox(
                    color: Color(0xFF232428),
                    child: Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFFE7C44D), strokeWidth: 2.5),
                    ),
                  )
                : imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) =>
                            progress == null
                                ? child
                                : const ColoredBox(
                                    color: Color(0xFF232428),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          color: Color(0xFFE7C44D),
                                          strokeWidth: 2.5),
                                    ),
                                  ),
                        errorBuilder: (_, __, ___) =>
                            const _DefaultAvatar(),
                      )
                    : const _DefaultAvatar(),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onTap: isUploading ? null : onTap,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Color(0xFFE7C44D),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt_rounded,
                  size: 15, color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}

class _DefaultAvatar extends StatelessWidget {
  const _DefaultAvatar();
  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFF232428),
      child: Center(
          child: Icon(Icons.person_rounded,
              color: Color(0xFFE7C44D), size: 44)),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 8,
                  letterSpacing: 0.8)),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);
  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFFE7C44D),
        fontSize: 10,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseRow(
      icon: icon,
      title: title,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
                color: Colors.white.withOpacity(0.5), fontSize: 12),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded,
                color: Colors.white24, size: 16),
          ],
        ],
      ),
      onTap: onTap,
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool danger;
  final VoidCallback onTap;
  const _ActionRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.danger = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      titleColor: danger ? const Color(0xFFFF6B6B) : Colors.white,
      iconColor: danger ? const Color(0xFFFF6B6B) : const Color(0xFFE7C44D),
      trailing: Icon(Icons.chevron_right_rounded,
          color: danger ? const Color(0xFFFF6B6B) : Colors.white24,
          size: 18),
      onTap: onTap,
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        activeColor: const Color(0xFFE7C44D),
        inactiveThumbColor: Colors.white38,
        inactiveTrackColor: Colors.white12,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        onChanged: onChanged,
      ),
    );
  }
}

class _BaseRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? titleColor;
  final Color? iconColor;
  final Widget trailing;
  final VoidCallback? onTap;

  const _BaseRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.titleColor,
    this.iconColor,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(
                  color: Colors.white.withOpacity(0.04))),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E24),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon,
                  color:
                      iconColor ?? const Color(0xFFE7C44D),
                  size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: subtitle == null
                  ? Text(
                      title,
                      style: TextStyle(
                        color: titleColor ?? Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: titleColor ?? Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.35),
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
