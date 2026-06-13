import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';

class ExamTypeScreen extends StatelessWidget {
  const ExamTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Imtihon turi")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _ExamTypeCard(
              icon: Icons.quiz_rounded,
              title: 'Mock imtihon',
              subtitle: '20 ta tasodifiy savol • 20 daqiqa • 85% o\'tish',
              color: AppColors.primary,
              onTap: () => context.push('/exam/start?type=mock_exam'),
            ),
            const SizedBox(height: 12),
            _ExamTypeCard(
              icon: Icons.library_books_rounded,
              title: 'Bilet bo\'yicha mashq',
              subtitle: 'Har bir biletni alohida o\'ting',
              color: const Color(0xFF2E7D32),
              onTap: () => context.go('/tickets'),
            ),
            const SizedBox(height: 12),
            _ExamTypeCard(
              icon: Icons.directions_run_rounded,
              title: 'Marathon rejimi',
              subtitle: 'Barcha savollar ketma-ket • Cheksiz vaqt',
              color: const Color(0xFFE65100),
              onTap: () => context.push('/exam/start?type=marathon'),
            ),
            const SizedBox(height: 12),
            _ExamTypeCard(
              icon: Icons.history_rounded,
              title: 'Natijalar tarixi',
              subtitle: 'Oldingi imtihon natijalaringiz',
              color: const Color(0xFF7B1FA2),
              onTap: () => context.push('/exam/history'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamTypeCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ExamTypeCard({
    required this.icon, required this.title,
    required this.subtitle, required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                    style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle,
                    style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}
