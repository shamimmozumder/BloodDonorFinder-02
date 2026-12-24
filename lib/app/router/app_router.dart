import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/blood_donor/data/models/donor_model.dart';

import '../../features/blood_donor/presentation/screens/splash_screen.dart';
import '../../features/blood_donor/presentation/screens/donor_list_screen.dart';
import '../../features/blood_donor/presentation/screens/donor_details_screen.dart';
import '../../features/blood_donor/presentation/screens/filter_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',

  routes: [
    // Splash Screen
    GoRoute(
      path: '/',
      builder: (context, state) {
        return const SplashScreen();
      },
    ),

    // Donor List Screen
    GoRoute(
      path: '/donors',
      builder: (context, state) {
        return const DonorListScreen();
      },
    ),

    // Donor Details Screen
    GoRoute(
      path: '/donor-details',
      builder: (context, state) {
        final donor = state.extra as DonorModel;

        return DonorDetailsScreen(
          donor: donor,
        );
      },
    ),

    // Filter Screen
    GoRoute(
      path: '/filters',
      builder: (context, state) {
        return const FilterScreen();
      },
    ),
  ],
);
