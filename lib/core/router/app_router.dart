import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kairos_app/features/auth/presentation/viewmodels/auth_viewmodel.dart';
import 'package:kairos_app/features/auth/presentation/views/login_screen.dart';
import 'package:kairos_app/features/auth/presentation/views/register_screen.dart';
import 'package:kairos_app/features/auth/presentation/views/splash_screen.dart';
import 'package:kairos_app/features/profile/presentation/views/home_shell_screen.dart';
import 'package:kairos_app/features/profile/presentation/views/profile_setup_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<AuthState>(
    ref.read(authViewModelProvider),
  );

  ref.listen<AuthState>(authViewModelProvider, (_, next) {
    authNotifier.value = next;
  });

  ref.onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, routerState) {
      final auth = authNotifier.value;
      final location = routerState.matchedLocation;

      if (auth.status == AuthStatus.initial) {
        return location == '/splash' ? null : '/splash';
      }

      if (!auth.isAuthenticated) {
        final isAuthRoute = location == '/login' || location == '/register';
        return isAuthRoute ? null : '/login';
      }

      final user = auth.user!;
      if (!user.isProfileComplete) {
        return location == '/profile/setup' ? null : '/profile/setup';
      }

      if (location == '/splash' ||
          location == '/login' ||
          location == '/register' ||
          location == '/profile/setup') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/profile/setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProfileSetupScreen(isEditing: true),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeShellScreen(),
      ),
    ],
  );
});
