import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load API token from .env file
  await dotenv.load(fileName: '.env');

  runApp(
    const ProviderScope(
      child: BloodDonorFinderApp(),
    ),
  );
}
