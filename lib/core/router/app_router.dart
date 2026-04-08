import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/scan/screens/camera_screen.dart';
import '../../features/scan/screens/results_screen.dart';
import '../../features/stats/screens/stats_screen.dart';
import '../../shared/widgets/swaq_bottom_nav.dart';

// Public routes that never redirect
const _publicRoutes = {'/splash', '/onboarding', '/login', '/register'};

/// A ChangeNotifier that listens to auth state changes and triggers GoRouter
/// redirect without recreating the entire router.
class _AuthNotifierListenable extends ChangeNotifier {
  _AuthNotifierListenable(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;

  AuthState get authState => _ref.read(authProvider);
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = _AuthNotifierListenable(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final authState = authNotifier.authState;
      final path = state.uri.path;
      final isPublic = _publicRoutes.any((r) => path.startsWith(r));

      if (authState.status == AuthStatus.unknown) {
        return path == '/splash' ? null : '/splash';
      }

      if (authState.status == AuthStatus.unauthenticated && !isPublic) {
        return '/login';
      }

      if (authState.status == AuthStatus.authenticated) {
        if (authState.profileRequired && path != '/profile/edit') {
          return '/profile/edit';
        }

        if (!authState.profileRequired &&
            (isPublic ||
                path == '/profile/edit' && state.extra != 'allow_edit')) {
          // Provide a way to actually edit profile from inside the app, but block from landing page if not needed.
          // Since '/profile/edit' is a valid internal route, we must distinguish if they are forced or just navigating.
          // However, simple solution: only redirect out of public routes
          if (isPublic) return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // Results screen outside shell — no bottom nav (#25)
      GoRoute(
        path: '/scan/results',
        builder: (context, state) => const ResultsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/scan',
            builder: (context, state) => const CameraScreen(),
          ),
          GoRoute(
            path: '/stats',
            builder: (context, state) => const StatsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/profile/edit',
            builder: (context, state) => const EditProfileScreen(),
          ),
        ],
      ),
    ],
  );
});

class _MainShell extends StatelessWidget {
  const _MainShell({required this.child});

  final Widget child;

  int _locationToIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/scan')) return 1;
    if (location.startsWith('/stats')) return 2;
    if (location.startsWith('/profile')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: SwaqBottomNav(
        currentIndex: _locationToIndex(context),
        onTap: (i) {
          switch (i) {
            case 0:
              context.go('/home');
            case 1:
              context.go('/scan');
            case 2:
              context.go('/stats');
            case 3:
              context.go('/profile');
          }
        },
      ),
    );
  }
}
