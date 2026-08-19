import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'services/preference_service.dart';
import 'providers/service_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientation to portrait primarily, but responsive to orientation changes
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Status bar styling to match vintage casing
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFC7BBA2),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  final preferenceService = await PreferenceService.create();

  runApp(
    ProviderScope(
      overrides: [
        preferenceServiceProvider.overrideWithValue(preferenceService),
      ],
      child: const EnglishCassetteApp(),
    ),
  );
}
