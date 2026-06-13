import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/app_widgets.dart';

class _OnboardPage {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;

  const _OnboardPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  final _pages = const [
    _OnboardPage(
      emoji: '📚',
      title: "70+ rasmiy bilet",
      subtitle: "O'zbekiston YHQ bo'yicha barcha rasmiy imtihon biletlari bir joyda. Real imtihonga tayyorlan!",
      color: AppColors.primary,
    ),
    _OnboardPage(
      emoji: '🚦',
      title: "Yo'l belgilari",
      subtitle: "Barcha yo'l belgilarini guruhlar bo'yicha o'rgan. Har bir belgi uchun batafsil tavsif.",
      color: Color(0xFF2E7D32),
    ),
    _OnboardPage(
      emoji: '🎬',
      title: "O'quv videolari",
      subtitle: "YHQ qoidalari bo'yicha video darslar. Ko'rish orqali tezroq o'rgan!",
      color: Color(0xFFE65100),
    ),
    _OnboardPage(
      emoji: '📊',
      title: "Statistika va progress",
      subtitle: "Har bir bilet bo'yicha progressingizni kuzating. Natijalaringizni tahlil qiling.",
      color: Color(0xFF7B1FA2),
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingKey, true);
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TextButton(
                  onPressed: _finish,
                  child: const Text("O'tkazib yuborish",
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 140, height: 140,
                          decoration: BoxDecoration(
                            color: page.color.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(page.emoji,
                              style: const TextStyle(fontSize: 64),
                            ),
                          ),
                        )
                        .animate(key: ValueKey(index))
                        .scale(duration: 500.ms, curve: Curves.elasticOut),

                        const SizedBox(height: 40),

                        Text(page.title,
                          style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800,
                            color: page.color, height: 1.3,
                          ),
                          textAlign: TextAlign.center,
                        )
                        .animate(key: ValueKey('title_$index'))
                        .fadeIn(delay: 200.ms, duration: 400.ms)
                        .slideY(begin: 0.3, end: 0),

                        const SizedBox(height: 16),

                        Text(page.subtitle,
                          style: const TextStyle(
                            fontSize: 15, color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.center,
                        )
                        .animate(key: ValueKey('sub_$index'))
                        .fadeIn(delay: 350.ms, duration: 400.ms),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _currentPage
                        ? _pages[_currentPage].color
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),

            const SizedBox(height: 32),

            // Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: GradientButton(
                text: _currentPage == _pages.length - 1 ? "Boshlash" : "Keyingisi",
                onPressed: _nextPage,
                color: _pages[_currentPage].color,
                icon: _currentPage == _pages.length - 1
                    ? Icons.rocket_launch_rounded
                    : Icons.arrow_forward_rounded,
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
