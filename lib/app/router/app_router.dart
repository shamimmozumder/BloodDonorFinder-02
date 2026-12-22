import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/blood_donor/presentation/screens/splash_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),
  ],
);
