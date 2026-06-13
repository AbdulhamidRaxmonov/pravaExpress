import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth/providers/auth_provider.dart';

final profileStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final res = await ApiClient.instance.getProfileStats();
  return res['data'] ?? {};
});

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final statsAsync = ref.watch(profileStatsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Avatar
                      Stack(
                        children: [
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.2),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: user?.avatar != null
                                ? ClipOval(
                                    child: Image.network(user!.avatar!, fit: BoxFit.cover),
                                  )
                                : Center(
                                    child: Text(
                                      (user?.name ?? 'U').substring(0, 1).toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 36, fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        user?.name ?? '',
                        style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      if (user?.phone != null)
                        Text(user!.phone!,
                          style: TextStyle(
                            fontSize: 13, color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      if (user?.isPremium == true)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star_rounded, size: 14, color: Colors.black),
                              SizedBox(width: 4),
                              Text('Premium',
                                style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w800,
                                  color: Colors.black,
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
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_rounded, color: Colors.white),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Stats
                  statsAsync.when(
                    loading: () => const ShimmerCard(height: 120),
                    error: (_, __) => const SizedBox(),
                    data: (stats) => _buildStatsGrid(stats),
                  ),

                  const SizedBox(height: 16),

                  // Menu items
                  _buildMenuSection("Faoliyat", [
                    _MenuItem(
                      icon: Icons.history_rounded,
                      label: 'Imtihon tarixi',
                      color: AppColors.primary,
                      onTap: () => context.push('/exam/history'),
                    ),
                    _MenuItem(
                      icon: Icons.favorite_rounded,
                      label: 'Sevimli savollar',
                      color: AppColors.error,
                      onTap: () => context.push('/favorites'),
                    ),
                    _MenuItem(
                      icon: Icons.notifications_rounded,
                      label: 'Bildirishnomalar',
                      color: AppColors.warning,
                      onTap: () => context.push('/notifications'),
                    ),
                  ]),

                  const SizedBox(height: 12),

                  _buildMenuSection("Sozlamalar", [
                    _MenuItem(
                      icon: Icons.language_rounded,
                      label: 'Til: ${user?.language == "ru" ? "Русский" : "O\'zbek"}',
                      color: const Color(0xFF1976D2),
                      onTap: () => context.push('/settings'),
                    ),
                    _MenuItem(
                      icon: Icons.person_rounded,
                      label: 'Profil tahrirlash',
                      color: const Color(0xFF7B1FA2),
                      onTap: () => context.push('/settings'),
                    ),
                  ]),

                  const SizedBox(height: 12),

                  _buildMenuSection("Boshqa", [
                    _MenuItem(
                      icon: Icons.info_rounded,
                      label: 'Ilova haqida',
                      color: AppColors.textSecondary,
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.logout_rounded,
                      label: 'Chiqish',
                      color: AppColors.error,
                      onTap: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: const Text("Chiqish"),
                            content: const Text("Tizimdan chiqmoqchimisiz?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Yo'q"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.error,
                                ),
                                child: const Text("Chiqish"),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ref.read(authProvider.notifier).logout();
                          if (context.mounted) context.go('/login');
                        }
                      },
                    ),
                  ]),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Map<String, dynamic> stats) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            value: '${stats['total_exams'] ?? 0}',
            label: 'Imtihonlar',
            icon: Icons.assignment_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            value: '${stats['pass_rate'] ?? 0}%',
            label: "O'tish",
            icon: Icons.trending_up_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: StatCard(
            value: '${stats['watched_videos'] ?? 0}',
            label: 'Video',
            icon: Icons.play_circle_rounded,
            color: const Color(0xFFE65100),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection(String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title,
            style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700,
              color: AppColors.textHint, letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.vertical(
                      top: i == 0 ? const Radius.circular(14) : Radius.zero,
                      bottom: i == items.length - 1 ? const Radius.circular(14) : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: item.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, size: 18, color: item.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(item.label,
                              style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios_rounded,
                            size: 13, color: item.color.withOpacity(0.5)),
                        ],
                      ),
                    ),
                  ),
                  if (i < items.length - 1)
                    const Divider(height: 1, indent: 64),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon, required this.label,
    required this.color, required this.onTap,
  });
}
