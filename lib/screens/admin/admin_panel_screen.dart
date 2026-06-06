import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/admin_service.dart';
import '../../data/challenge_seed_data.dart';
import 'admin_challenge_editor_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF06070A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111215),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Color(0xFFE7C44D), size: 20),
            SizedBox(width: 8),
            Text(
              'Admin Panel',
              style: TextStyle(
                  color: Color(0xFFE7C44D),
                  fontSize: 18,
                  fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFF8A8A8A), size: 20),
            onPressed: () async {
              final nav = Navigator.of(context);
              await FirebaseAuth.instance.signOut();
              nav.pushReplacementNamed('/login');
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFFE7C44D),
          unselectedLabelColor: const Color(0xFF8A8A8A),
          indicatorColor: const Color(0xFFE7C44D),
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle:
              const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(icon: Icon(Icons.dashboard_outlined, size: 16), text: 'Dashboard'),
            Tab(icon: Icon(Icons.extension_outlined, size: 16), text: 'Challenges'),
            Tab(icon: Icon(Icons.people_outline, size: 16), text: 'Users'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _DashboardTab(),
          _ChallengesTab(),
          _UsersTab(),
        ],
      ),
    );
  }
}

// ── Dashboard ──────────────────────────────────────────────────────────────

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminService.usersStream(),
      builder: (context, usersSnap) {
        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: AdminService.customChallengesStream(),
          builder: (context, chalSnap) {
            final userCount = usersSnap.data?.docs.length ?? 0;
            final customCount = chalSnap.data?.docs.length ?? 0;
            final recentUsers = usersSnap.data?.docs.take(5).toList() ?? [];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111215),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFE7C44D).withOpacity(0.25)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7C44D).withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.admin_panel_settings,
                              color: Color(0xFFE7C44D), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome, Admin',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Manage DeenMate content & users',
                              style: TextStyle(
                                  color: Color(0xFF8A8A8A), fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stats row
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.people_outline,
                          value: '$userCount',
                          label: 'Total Users',
                          color: Colors.lightBlue,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.extension_outlined,
                          value: '${6 + customCount}',
                          label: 'Challenges',
                          color: const Color(0xFFE7C44D),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.add_circle_outline,
                          value: '$customCount',
                          label: 'Custom',
                          color: Colors.greenAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  const Text(
                    'RECENT USERS',
                    style: TextStyle(
                      color: Color(0xFF8A8A8A),
                      fontSize: 9,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (usersSnap.connectionState == ConnectionState.waiting)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                            color: Color(0xFFE7C44D), strokeWidth: 2),
                      ),
                    )
                  else if (recentUsers.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text('No users yet',
                            style: TextStyle(
                                color: Color(0xFF8A8A8A), fontSize: 13)),
                      ),
                    )
                  else
                    ...recentUsers.map((doc) {
                      final d = doc.data();
                      final name = d['name'] ?? 'Unknown';
                      final email = d['email'] ?? '';
                      final isAdmin = d['isAdmin'] == true;
                      return _UserTile(
                          name: name, email: email, isAdmin: isAdmin);
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(color: Color(0xFF8A8A8A), fontSize: 10)),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final String name;
  final String email;
  final bool isAdmin;

  const _UserTile(
      {required this.name, required this.email, required this.isAdmin});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111215),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE7C44D).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(
                    color: Color(0xFFE7C44D),
                    fontWeight: FontWeight.w700,
                    fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    if (isAdmin) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7C44D).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('ADMIN',
                            style: TextStyle(
                                color: Color(0xFFE7C44D),
                                fontSize: 7,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(email,
                    style: const TextStyle(
                        color: Color(0xFF8A8A8A), fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Challenges ─────────────────────────────────────────────────────────────

const _diffColors = {
  'Easy': Colors.green,
  'Medium': Colors.orange,
  'Hard': Colors.red,
  'Expert': Colors.purple,
};

const _builtInMeta = [
  {'key': 'quran_reading', 'icon': Icons.menu_book},
  {'key': 'five_prayers', 'icon': Icons.mosque},
  {'key': 'azkar', 'icon': Icons.wb_sunny},
  {'key': 'good_deed', 'icon': Icons.volunteer_activism},
  {'key': 'no_music', 'icon': Icons.music_off},
  {'key': 'full_transformation', 'icon': Icons.local_fire_department},
];

class _ChallengesTab extends StatelessWidget {
  const _ChallengesTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminService.customChallengesStream(),
      builder: (context, snap) {
        final customDocs = snap.data?.docs ?? [];

        return Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BUILT-IN CHALLENGES',
                    style: TextStyle(
                      color: Color(0xFF8A8A8A),
                      fontSize: 9,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),

                  ..._builtInMeta.map((meta) {
                    final key = meta['key'] as String;
                    final data = completeChallengeDatabase[key]!;
                    final diff = data['difficulty'] as String;
                    final days = (data['tasks'] as Map).length;
                    final icon = meta['icon'] as IconData;
                    final color = _diffColors[diff] ?? Colors.grey;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111215),
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(color: const Color(0xFF2A2A2A)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(icon, color: color, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['name'] as String,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Row(children: [
                                  _badge(diff, color),
                                  const SizedBox(width: 6),
                                  _badge('$days days',
                                      const Color(0xFF8A8A8A)),
                                ]),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E23),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: const Text('BUILT-IN',
                                style: TextStyle(
                                    color: Color(0xFF666666),
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CUSTOM CHALLENGES',
                        style: TextStyle(
                          color: Color(0xFF8A8A8A),
                          fontSize: 9,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text('${customDocs.length} total',
                          style: const TextStyle(
                              color: Color(0xFF8A8A8A), fontSize: 10)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (snap.connectionState == ConnectionState.waiting)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(
                            color: Color(0xFFE7C44D), strokeWidth: 2),
                      ),
                    )
                  else if (customDocs.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(Icons.add_circle_outline,
                                color: const Color(0xFFE7C44D).withOpacity(0.35),
                                size: 40),
                            const SizedBox(height: 10),
                            const Text(
                              'No custom challenges yet.\nTap + to create one.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Color(0xFF8A8A8A), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...customDocs.map((doc) {
                      final d = doc.data();
                      final name = d['name'] ?? 'Unnamed';
                      final diff = d['difficulty'] ?? 'Easy';
                      final days = d['totalDays'] ?? 0;
                      final color = _diffColors[diff] ?? Colors.grey;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111215),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: const Color(0xFFE7C44D).withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7C44D).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.extension_outlined,
                                  color: Color(0xFFE7C44D), size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    _badge(diff, color),
                                    const SizedBox(width: 6),
                                    _badge('$days days',
                                        const Color(0xFF8A8A8A)),
                                  ]),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  color: Color(0xFFE7C44D), size: 18),
                              onPressed: () async {
                                final ok = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AdminChallengeEditorScreen(
                                      challengeId: doc.id,
                                      existingData: d,
                                    ),
                                  ),
                                );
                                if (ok == true && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Challenge updated!')),
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.redAccent, size: 18),
                              onPressed: () =>
                                  _confirmDelete(context, doc.id, name),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),

            // FAB
            Positioned(
              bottom: 20,
              right: 16,
              child: FloatingActionButton(
                backgroundColor: const Color(0xFFE7C44D),
                foregroundColor: Colors.black,
                onPressed: () async {
                  final ok = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AdminChallengeEditorScreen()),
                  );
                  if (ok == true && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Challenge added successfully!')),
                    );
                  }
                },
                child: const Icon(Icons.add),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1F),
        title: const Text('Delete Challenge',
            style: TextStyle(color: Colors.white)),
        content: Text('Delete "$name"? This cannot be undone.',
            style: const TextStyle(color: Color(0xFF8A8A8A))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF8A8A8A))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await AdminService.deleteChallenge(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Challenge deleted')));
      }
    }
  }

  static Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 9, fontWeight: FontWeight.w600)),
      );
}

// ── Users ──────────────────────────────────────────────────────────────────

class _UsersTab extends StatelessWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: AdminService.usersStream(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
                color: Color(0xFFE7C44D), strokeWidth: 2),
          );
        }

        final docs = snap.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Text('No users found',
                style: TextStyle(color: Color(0xFF8A8A8A))),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final doc = docs[i];
            final d = doc.data();
            final name = d['name'] ?? 'Unknown';
            final email = d['email'] ?? '';
            final isAdmin = d['isAdmin'] == true;
            final streak = d['dayStreak'] ?? 0;
            final points = d['totalPoints'] ?? 0;

            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF111215),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isAdmin
                      ? const Color(0xFFE7C44D).withOpacity(0.4)
                      : const Color(0xFF2A2A2A),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7C44D).withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: const TextStyle(
                            color: Color(0xFFE7C44D),
                            fontWeight: FontWeight.w700,
                            fontSize: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(name,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600)),
                            ),
                            if (isAdmin) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 5, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE7C44D).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text('ADMIN',
                                    style: TextStyle(
                                        color: Color(0xFFE7C44D),
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(email,
                            style: const TextStyle(
                                color: Color(0xFF8A8A8A), fontSize: 10)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.local_fire_department,
                                color: Colors.orange, size: 12),
                            const SizedBox(width: 2),
                            Text('$streak',
                                style: const TextStyle(
                                    color: Color(0xFF8A8A8A), fontSize: 10)),
                            const SizedBox(width: 10),
                            const Icon(Icons.stars,
                                color: Color(0xFFE7C44D), size: 12),
                            const SizedBox(width: 2),
                            Text('$points pts',
                                style: const TextStyle(
                                    color: Color(0xFF8A8A8A), fontSize: 10)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert,
                        color: Color(0xFF8A8A8A), size: 18),
                    color: const Color(0xFF1E1E23),
                    onSelected: (value) async {
                      if (value == 'make_admin') {
                        await AdminService.toggleUserAdmin(doc.id, true);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('$name is now an admin')),
                          );
                        }
                      } else if (value == 'remove_admin') {
                        await AdminService.toggleUserAdmin(doc.id, false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    '$name admin access removed')),
                          );
                        }
                      }
                    },
                    itemBuilder: (_) => [
                      if (!isAdmin)
                        const PopupMenuItem(
                          value: 'make_admin',
                          child: Row(
                            children: [
                              Icon(Icons.admin_panel_settings,
                                  color: Color(0xFFE7C44D), size: 16),
                              SizedBox(width: 8),
                              Text('Make Admin',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 13)),
                            ],
                          ),
                        )
                      else
                        const PopupMenuItem(
                          value: 'remove_admin',
                          child: Row(
                            children: [
                              Icon(Icons.person_remove_outlined,
                                  color: Colors.orange, size: 16),
                              SizedBox(width: 8),
                              Text('Remove Admin',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 13)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
