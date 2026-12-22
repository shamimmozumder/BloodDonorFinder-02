import 'package:flutter/material.dart';

import 'router/app_router.dart';

class BloodDonorFinderApp extends StatelessWidget {
  const BloodDonorFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Blood Donor Finder',
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
        ),
      ),
    );
  }
}
