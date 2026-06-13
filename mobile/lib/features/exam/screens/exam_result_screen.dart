import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../providers/exam_provider.dart';

class ExamResultScreen extends ConsumerWidget {
  const ExamResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(examProvider).result;

    if (result == null) {
      return Scaffold(
        body: EmptyStateWidget(
          icon: Icons.quiz_outlined,
          title: 'Natija topilmadi',
          action: ElevatedButton(
            onPressed: () => context.go('/home'),
            child: const Text('Bosh sahifaga'),
          ),
        ),
      );
    }

    final passed = result.passed;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Result header
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: passed
                      ? [const Color(0xFF1B5E20), const Color(0xFF2E7D32)]
                      : [const Color(0xFFB71C1C), const Color(0xFFC62828)],
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Result icon
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          passed
                              ? Icons.emoji_events_rounded
                              : Icons.sentiment_dissatisfied_rounded,
                          size: 50, color: Colors.white,
                        ),
                      )
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.elasticOut),

                      const SizedBox(height: 16),

                      Text(
                        passed ? "Tabriklaymiz! 🎉" : "Afsuski...",
                        style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.3),

                      Text(
                        passed ? "Imtihondan o'tdingiz!" : "Imtihondan o'ta olmadingiz",
                        style: TextStyle(
                          fontSize: 15, color: Colors.white.withOpacity(0.85),
                        ),
                      ).animate(delay: 300.ms).fadeIn(),

                      const SizedBox(height: 24),

                      // Score circle
                      Container(
                        width: 110, height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('${result.scorePercent.toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.w900,
                                  color: passed ? AppColors.success : AppColors.error,
                                ),
                              ),
                              Text('Ball',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: passed ? AppColors.success : AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .animate(delay: 400.ms)
                      .scale(duration: 500.ms, curve: Curves.elasticOut),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Stats grid
                  Row(
                    children: [
                      Expanded(
                        child: _ResultStatCard(
                          value: '${result.correctAnswers}',
                          label: "To'g'ri",
                          color: AppColors.success,
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ResultStatCard(
                          value: '${result.wrongAnswers}',
                          label: "Noto'g'ri",
                          color: AppColors.error,
                          icon: Icons.cancel_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ResultStatCard(
                          value: '${result.skippedAnswers}',
                          label: 'O\'tkazildi',
                          color: AppColors.warning,
                          icon: Icons.skip_next_rounded,
                        ),
                      ),
                    ],
                  ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2),

                  const SizedBox(height: 20),

                  // Pie chart
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        const Text('Natija taqsimoti',
                          style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 160,
                          child: PieChart(
                            PieChartData(
                              sections: [
                                PieChartSectionData(
                                  value: result.correctAnswers.toDouble(),
                                  color: AppColors.success,
                                  title: '${result.correctAnswers}',
                                  radius: 60,
                                  titleStyle: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                if (result.wrongAnswers > 0)
                                  PieChartSectionData(
                                    value: result.wrongAnswers.toDouble(),
                                    color: AppColors.error,
                                    title: '${result.wrongAnswers}',
                                    radius: 60,
                                    titleStyle: const TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                if (result.skippedAnswers > 0)
                                  PieChartSectionData(
                                    value: result.skippedAnswers.toDouble(),
                                    color: AppColors.warning,
                                    title: '${result.skippedAnswers}',
                                    radius: 60,
                                    titleStyle: const TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                              ],
                              centerSpaceRadius: 30,
                              sectionsSpace: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _LegendItem(color: AppColors.success, label: "To'g'ri"),
                            _LegendItem(color: AppColors.error, label: "Noto'g'ri"),
                            _LegendItem(color: AppColors.warning, label: "O'tkazildi"),
                          ],
                        ),
                      ],
                    ),
                  ).animate(delay: 600.ms).fadeIn(),

                  const SizedBox(height: 16),

                  // Time info
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _InfoItem(
                          icon: Icons.timer_rounded,
                          label: 'Vaqt',
                          value: _formatTime(result.timeSpent),
                        ),
                        _InfoItem(
                          icon: Icons.quiz_rounded,
                          label: 'Jami savol',
                          value: '${result.totalQuestions}',
                        ),
                        _InfoItem(
                          icon: Icons.flag_rounded,
                          label: "O'tish chegarasi",
                          value: '${result.passThreshold.toInt()}%',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ref.read(examProvider.notifier).reset();
                            context.go('/home');
                          },
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('Bosh sahifa'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ref.read(examProvider.notifier).reset();
                            context.pushReplacement('/exam/start?type=mock_exam');
                          },
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Qayta urinish'),
                        ),
                      ),
                    ],
                  ).animate(delay: 700.ms).fadeIn().slideY(begin: 0.3),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2,'0')}:${secs.toString().padLeft(2,'0')}';
  }
}

class _ResultStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final IconData icon;

  const _ResultStatCard({
    required this.value, required this.label,
    required this.color, required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(value,
            style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.w800, color: color,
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

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(value,
          style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
    );
  }
}
