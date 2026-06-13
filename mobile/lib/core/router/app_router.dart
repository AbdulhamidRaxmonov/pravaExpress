import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/home/screens/main_shell.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/tickets/screens/tickets_screen.dart';
import '../../features/tickets/screens/ticket_detail_screen.dart';
import '../../features/exam/screens/exam_type_screen.dart';
import '../../features/exam/screens/exam_screen.dart';
import '../../features/exam/screens/exam_result_screen.dart';
import '../../features/exam/screens/exam_history_screen.dart';
import '../../features/signs/screens/signs_screen.dart';
import '../../features/signs/screens/sign_group_screen.dart';
import '../../features/signs/screens/sign_detail_screen.dart';
import '../../features/videos/screens/videos_screen.dart';
import '../../features/videos/screens/video_player_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/favorites_screen.dart';
import '../../features/profile/screens/notifications_screen.dart';
import '../../features/profile/screens/settings_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isSplash = state.matchedLocation == '/splash';
      final isOnboarding = state.matchedLocation == '/onboarding';
      final isLogin = state.matchedLocation == '/login';
      final isRegister = state.matchedLocation == '/register';

      if (isSplash || isOnboarding) return null;
      if (!isAuth && !isLogin && !isRegister) return '/login';
      if (isAuth && (isLogin || isRegister)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash',      builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding',  builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login',       builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register',    builder: (_, __) => const RegisterScreen()),

      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const HomeScreen(),
          ),
          GoRoute(
            path: '/tickets',
            builder: (_, __) => const TicketsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, state) => TicketDetailScreen(
                  ticketId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
          GoRoute(path: '/signs',    builder: (_, __) => const SignsScreen()),
          GoRoute(path: '/videos',   builder: (_, __) => const VideosScreen()),
          GoRoute(path: '/profile',  builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Full-screen routes (outside shell)
      GoRoute(
        path: '/exam',
        builder: (_, __) => const ExamTypeScreen(),
        routes: [
          GoRoute(
            path: 'start',
            builder: (_, state) => ExamScreen(
              examType: state.uri.queryParameters['type'] ?? 'mock_exam',
              ticketId: state.uri.queryParameters['ticket_id'] != null
                  ? int.tryParse(state.uri.queryParameters['ticket_id']!)
                  : null,
            ),
          ),
          GoRoute(
            path: 'result',
            builder: (_, __) => const ExamResultScreen(),
          ),
          GoRoute(
            path: 'history',
            builder: (_, __) => const ExamHistoryScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/signs/group/:id',
        builder: (_, state) => SignGroupScreen(
          groupId: int.parse(state.pathParameters['id']!),
          groupName: state.uri.queryParameters['name'] ?? '',
          groupColor: state.uri.queryParameters['color'],
        ),
      ),
      GoRoute(
        path: '/signs/detail/:id',
        builder: (_, state) => SignDetailScreen(
          signId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/videos/play/:id',
        builder: (_, state) => VideoPlayerScreen(
          videoId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(path: '/favorites',     builder: (_, __) => const FavoritesScreen()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/settings',      builder: (_, __) => const SettingsScreen()),
    ],
  );
});
