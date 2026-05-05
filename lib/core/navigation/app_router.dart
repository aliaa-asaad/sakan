import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/register/ui/register_screen.dart';
import '../../features/track/ui/track_screen.dart';
import '../../features/courses/ui/courses_screen.dart';
import '../../features/admin/ui/admin_dashboard_screen.dart';
import '../../features/admin/ui/admin_applicants_screen.dart';
import '../../features/admin/ui/admin_import_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) async {
      final user = FirebaseAuth.instance.currentUser;
      final isAuthRoute = state.matchedLocation.startsWith('/admin') ||
          state.matchedLocation == '/login';

      if (state.matchedLocation.startsWith('/admin') &&
          state.matchedLocation != '/admin/login') {
        if (user == null) return '/admin/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (ctx, state) => const HomeScreen()),
      GoRoute(path: '/login', builder: (ctx, state) => const LoginScreen()),
      GoRoute(
        path: '/register/:gender',
        builder: (ctx, state) =>
            RegisterScreen(gender: state.pathParameters['gender'] ?? 'male'),
      ),
      GoRoute(path: '/track', builder: (ctx, state) => const TrackScreen()),
      GoRoute(path: '/courses', builder: (ctx, state) => const CoursesScreen()),
      GoRoute(
        path: '/admin/login',
        builder: (ctx, state) => const LoginScreen(isAdmin: true),
      ),
      GoRoute(
        path: '/admin',
        builder: (ctx, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/applicants',
        builder: (ctx, state) => const AdminApplicantsScreen(),
      ),
      GoRoute(
        path: '/admin/import',
        builder: (ctx, state) => const AdminImportScreen(),
      ),
    ],
  );
}
