import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../features/cassette/cassette_screen.dart';
import 'theme.dart';

class EnglishCassetteApp extends StatelessWidget {
  const EnglishCassetteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '영어 찍찍이',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFC7BBA2),
        textTheme: GoogleFonts.notoSansKrTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: RetroTheme.rewindBarTop,
          surface: RetroTheme.casingBackground,
        ),
      ),
      home: const CassetteScreen(),
    );
  }
}
