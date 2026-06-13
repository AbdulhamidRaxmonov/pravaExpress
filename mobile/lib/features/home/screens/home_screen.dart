import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth/providers/auth_provider.dart';

final homeDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final res = await ApiClient.instance.getHome();
  return res['data'] ?? {};
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final homeAsync = ref.watch(homeDataProvider);
    final user = authState.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // AppBar
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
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
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _getGreeting(),
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    user?.name ?? 'Foydalanuvchi',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.push('/notifications'),
                              child: Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.notifications_outlined,
                                  color: Colors.white, size: 22),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: homeAsync.when(
              loading: () => _buildLoading(),
              error: (_, __) => _buildError(ref),
              data: (data) => _buildContent(context, data, user?.isPremium ?? false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, Map<String, dynamic> data, bool isPremium) {
    final categories = (data['categories'] as List? ?? []);
    final recentVideos = (data['recent_videos'] as List? ?? []);
    final userStats = data['user_stats'] as Map<String, dynamic>?;
    final lastProgress = userStats?['last_progress'] as Map<String, dynamic>?;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Quick Actions
          _buildQuickActions(context).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 24),

          // Continue card
          if (lastProgress != null) ...[
            _buildContinueCard(context, lastProgress).animate().fadeIn(delay: 150.ms),
            const SizedBox(height: 24),
          ],

          // Stats row
          if (userStats != null) ...[
            _buildStatsRow(userStats).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 24),
          ],

          // Categories
          const SectionHeader(title: "Kategoriyalar", actionText: "Hammasini ko'r"),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final cat = categories[i];
                return _CategoryChip(
                  code: cat['code'],
                  name: cat['name'],
                  ticketsCount: cat['tickets_count'] ?? 0,
                  onTap: () => context.push('/tickets?category_id=${cat['id']}'),
                );
              },
            ),
          ).animate().fadeIn(delay: 250.ms),

          const SizedBox(height: 24),

          // Recent Videos
          if (recentVideos.isNotEmpty) ...[
            SectionHeader(
              title: "So'nggi videolar",
              actionText: "Hammasi",
              onAction: () => context.go('/videos'),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentVideos.length.clamp(0, 4),
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final v = recentVideos[i];
                return _VideoListTile(
                  title: v['title'] ?? '',
                  thumbnail: v['thumbnail'] ?? '',
                  duration: v['duration'] ?? 0,
                  onTap: () => context.push('/videos/play/${v['id']}'),
                );
              },
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _QuickActionBtn(
                icon: Icons.quiz_rounded,
                label: 'Mock imtihon',
                color: Colors.white.withOpacity(0.2),
                onTap: () => context.push('/exam/start?type=mock_exam'),
              ),
              const SizedBox(width: 12),
              _QuickActionBtn(
                icon: Icons.library_books_rounded,
                label: 'Biletlar',
                color: Colors.white.withOpacity(0.2),
                onTap: () => context.go('/tickets'),
              ),
              const SizedBox(width: 12),
              _QuickActionBtn(
                icon: Icons.directions_run_rounded,
                label: 'Marathon',
                color: Colors.white.withOpacity(0.2),
                onTap: () => context.push('/exam/start?type=marathon'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinueCard(BuildContext context, Map<String, dynamic> progress) {
    final percent = (progress['completion_percent'] ?? 0).toDouble();
    return GestureDetector(
      onTap: () => context.push('/tickets/${progress['ticket_id']}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F8E9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC8E6C9)),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.play_circle_rounded,
                color: AppColors.success, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Davom ettirish",
                    style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                  Text(
                    "Bilet #${progress['ticket_number']} - ${percent.toStringAsFixed(0)}% bajarildi",
                    style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: percent / 100,
                    backgroundColor: AppColors.success.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.success),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.success),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(Map<String, dynamic> stats) {
    return Row(
      children: [
        Expanded(
          child: _MiniStat(
            value: '${stats['total_exams'] ?? 0}',
            label: 'Imtihonlar',
            icon: Icons.assignment_rounded,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MiniStat(
            value: '${stats['pass_rate'] ?? 0}%',
            label: "O'tish",
            icon: Icons.trending_up_rounded,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MiniStat(
            value: '${stats['completed_tickets'] ?? 0}',
            label: 'Biletlar',
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF7B1FA2),
          ),
        ),
      ],
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(4, (i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ShimmerCard(height: 80 + (i * 10).toDouble()),
        )),
      ),
    );
  }

  Widget _buildError(WidgetRef ref) {
    return EmptyStateWidget(
      icon: Icons.wifi_off_rounded,
      title: 'Internet bilan muammo',
      subtitle: 'Qayta urinib ko\'ring',
      action: ElevatedButton(
        onPressed: () => ref.invalidate(homeDataProvider),
        child: const Text('Qayta yuklash'),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Xayrli tong! ☀️";
    if (hour < 17) return "Xayrli kun! 👋";
    return "Xayrli kech! 🌙";
  }
}

// Sub-widgets
class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionBtn({
    required this.icon, required this.label,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 26),
              const SizedBox(height: 6),
              Text(label,
                style: const TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 1, overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String code;
  final String name;
  final int ticketsCount;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.code, required this.name,
    required this.ticketsCount, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(code,
                  style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text('$ticketsCount bilet',
              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _MiniStat({
    required this.value, required this.label,
    required this.icon, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(value,
            style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w800, color: color,
            ),
          ),
          Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _VideoListTile extends StatelessWidget {
  final String title;
  final String thumbnail;
  final int duration;
  final VoidCallback onTap;

  const _VideoListTile({
    required this.title, required this.thumbnail,
    required this.duration, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final mins = duration ~/ 60;
    final secs = duration % 60;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                thumbnail,
                width: 72, height: 52,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 72, height: 52,
                  color: AppColors.primary.withOpacity(0.1),
                  child: const Icon(Icons.play_circle_rounded,
                    color: AppColors.primary, size: 28),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                    style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 12, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(
                        '${mins.toString().padLeft(2,'0')}:${secs.toString().padLeft(2,'0')}',
                        style: const TextStyle(
                          fontSize: 11, color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.play_arrow_rounded,
                color: AppColors.primary, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
