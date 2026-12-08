import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_page.dart';
import '../features/auth/presentation/welcome_page.dart';
import '../features/blocker/presentation/blocker_page.dart';
import '../features/focus/presentation/focus_page.dart';
import '../features/home/home_page.dart';
import '../features/legal/legal_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/shell/app_shell.dart';
import '../features/sounds/presentation/sounds_page.dart';
import '../features/stats/presentation/statistics_page.dart';
import '../features/subjects/presentation/subjects_page.dart';
import '../features/tasks/presentation/tasks_page.dart';
import 'providers.dart';

const _authRoutes = {'/welcome', '/login', '/register', '/forgot'};

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);
  final onboarded = ref.watch(onboardingProvider);

  return GoRouter(
    initialLocation: '/home',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final loc = state.matchedLocation;

      if (!onboarded) return loc == '/onboarding' ? null : '/onboarding';
      if (loc == '/onboarding') return auth.signedIn ? '/home' : '/welcome';
      if (!auth.signedIn) return _authRoutes.contains(loc) ? null : '/welcome';
      if (_authRoutes.contains(loc)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingPage()),
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomePage()),
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthPage(mode: AuthMode.login),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const AuthPage(mode: AuthMode.register),
      ),
      GoRoute(
        path: '/forgot',
        builder: (context, state) => const AuthPage(mode: AuthMode.forgot),
      ),
      GoRoute(path: '/blocker', builder: (context, state) => const BlockerPage()),
      GoRoute(path: '/tasks', builder: (context, state) => const TasksPage()),
      GoRoute(path: '/subjects', builder: (context, state) => const SubjectsPage()),
      GoRoute(path: '/legal', builder: (context, state) => const LegalPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (context, state) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/focus', builder: (context, state) => const FocusPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/sounds', builder: (context, state) => const SoundsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/stats', builder: (context, state) => const StatisticsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
          ]),
        ],
      ),
    ],
  );
});
