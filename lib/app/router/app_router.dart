import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/blood_donor/presentation/screens/splash_screen.dart';
import '../../features/blood_donor/presentation/screens/donor_list_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: '/donors',
      builder: (context, state) {
        return const DonorListScreen();
      },
    ),
  ],
);
