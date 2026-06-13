import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/network/api_client.dart';
import '../../../core/widgets/app_widgets.dart';
import '../providers/exam_provider.dart';

class ExamHistoryScreen extends ConsumerWidget {
  const ExamHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(examStatisticsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Imtihon tarixi")),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyStateWidget(
          icon: Icons.error_outline,
          title: 'Xatolik',
          subtitle: e.toString(),
        ),
        data: (stats) => stats == null
            ? const EmptyStateWidget(
                icon: Icons.history_rounded,
                title: "Hali imtihon yo'q",
                subtitle: 'Birinchi imtihonni boshlang!',
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Stats overview
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryLight],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _StatItem(value: '${stats.totalExams}', label: 'Jami', color: Colors.white),
                              _StatItem(value: '${stats.passedExams}', label: "O'tdi", color: const Color(0xFF81C784)),
                              _StatItem(value: '${stats.failedExams}', label: "O'tmadi", color: const Color(0xFFEF9A9A)),
                              _StatItem(value: '${stats.passRate.toStringAsFixed(0)}%', label: "O'tish", color: const Color(0xFFFFD54F)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _StatItem(value: '${stats.avgScore.toStringAsFixed(0)}%', label: 'O\'rtacha', color: Colors.white),
                              _StatItem(value: '${stats.bestScore.toStringAsFixed(0)}%', label: 'Eng yaxshi', color: const Color(0xFF81C784)),
                              _StatItem(value: _formatTime(stats.totalTime), label: 'Jami vaqt', color: Colors.white),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "Imtihon tarixini ko'rish uchun \nneyargi versiyada yangilanish bo'ladi.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    return '${hours}s ${mins}d';
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
      ],
    );
  }
}
