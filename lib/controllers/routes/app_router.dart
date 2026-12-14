import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../dashboard_screen.dart';
import '../../screens/all_events_screens/categories_screens/category_screen.dart';
import '../../screens/auth_screens/auth_screen.dart';
import '../../screens/home_screen.dart';
import '../../splash_screen.dart';
import '../../utils/app_config.dart';
import '../models/auth_models/login_model.dart';
import '../models/club_models/events_model.dart';

const myEvents = {
  'ongoing': 0,
  'upcoming': 1,
  'completed': 2,
};

const allEvents = {
  'ongoing': 0,
  'upcoming': 1,
  'completed': 2,
};

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final prefs = AppConfig().preferences;

    final bool isLoggedIn = prefs?.getBool(AppConfig.isLogin) ?? false;

    final String location = state.uri.path;

    // ------------------------------------------------------------
    // SPLASH
    // ------------------------------------------------------------
    if (location == '/') {
      return null;
    }

    // ------------------------------------------------------------
    // DASHBOARD IS PUBLIC
    // ------------------------------------------------------------
    if (location == '/dash') {
      return null;
    }

    // ------------------------------------------------------------
    // LOGIN
    // ------------------------------------------------------------
    if (location == '/login') {
      // If logged in, don't show login
      if (isLoggedIn) {
        return '/my-events/ongoing';
      }

      return null;
    }

    // ------------------------------------------------------------
    // PROTECTED ROUTES
    // ------------------------------------------------------------
    final bool isProtectedRoute = location.startsWith('/my-events/') ||
        location.startsWith('/all-events/') ||
        location == '/add-category' ||
        location == '/add-rider' ||
        location == '/add-event' ||
        location == '/logout';

    if (isProtectedRoute && !isLoggedIn) {
      return '/login';
    }

    return null;
  },
  routes: [
    // ============================================================
    // SPLASH
    // ============================================================

    GoRoute(
      path: '/',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),

    // ============================================================
    // DASHBOARD
    // ============================================================

    GoRoute(
      path: '/dash',
      builder: (context, state) {
        return const DashboardScreen();
      },
    ),

    // ============================================================
    // LOGIN
    // ============================================================

    GoRoute(
      path: '/login',
      builder: (context, state) {
        return const AuthScreen();
      },
    ),

    // ============================================================
    // MY EVENTS
    // ============================================================

    GoRoute(
      path: '/my-events/:tab',
      builder: (context, state) {
        final String tabName = state.pathParameters['tab'] ?? 'ongoing';

        final int tabIndex = myEvents[tabName] ?? 0;

        return HomeScreen(
          initialIndex: 0,
          tapIndex: tabIndex,
        );
      },
    ),

    // ============================================================
    // ALL EVENTS
    // ============================================================

    GoRoute(
      path: '/all-events/:tab',
      builder: (context, state) {
        final String tabName = state.pathParameters['tab'] ?? 'ongoing';

        final int tabIndex = allEvents[tabName] ?? 0;

        return HomeScreen(
          initialIndex: 1,
          tapIndex: tabIndex,
        );
      },
    ),

    // ============================================================
    // ADD CATEGORY
    // ============================================================

    GoRoute(
      path: '/add-category',
      builder: (context, state) {
        return const HomeScreen(
          initialIndex: 2,
          tapIndex: 0,
        );
      },
    ),

    // ============================================================
    // ADD RIDER
    // ============================================================

    GoRoute(
      path: '/add-rider',
      builder: (context, state) {
        return const HomeScreen(
          initialIndex: 3,
          tapIndex: 0,
        );
      },
    ),

    // ============================================================
    // ADD EVENT
    // ============================================================

    GoRoute(
      path: '/add-event',
      builder: (context, state) {
        return const HomeScreen(
          initialIndex: 4,
          tapIndex: 0,
        );
      },
    ),

    // ============================================================
    // LOGOUT
    // ============================================================

    GoRoute(
      path: '/logout',
      builder: (context, state) {
        return const HomeScreen(
          initialIndex: 5,
          tapIndex: 0,
        );
      },
    ),

    GoRoute(
      path: '/category/:eventId',
      builder: (context, state) {
        final eventId = int.tryParse(state.pathParameters['eventId'] ?? '');

        final extra = state.extra as Map<String, dynamic>?;

        final event = extra?['event'] as Event?;
        final userDetails = extra?['userDetails'] as UserDetails?;
        final backRoute =
            extra?['backRoute'] as String? ?? '/my-events/ongoing';

        if (event == null || eventId == null) {
          return const Scaffold(body: Center(child: Text('Event not found')));
        }

        return CategoryScreen(
            event: event, userDetails: userDetails, backRoute: backRoute);
      },
    ),
  ],
);
