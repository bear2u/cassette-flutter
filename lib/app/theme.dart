import 'package:flutter/material.dart';

class RetroTheme {
  // Main Casing Colors (Warm vintage beige / cream plastic)
  static const Color casingBackground = Color(0xFFEDE4D1);
  static const Color casingLightBevel = Color(0xFFFBF7EE);
  static const Color casingDarkBevel = Color(0xFFBAAE97);
  static const Color casingBorder = Color(0xFF8B7F6B);
  static const Color casingGroove = Color(0xFF4A4035);
  static const Color casingDeepShadow = Color(0xFF2C241B);

  // Surface texture highlights
  static const Color casingHighlight = Color(0xFFFAF6EB);
  static const Color casingShadow = Color(0xFFD3C7AE);

  // Top Speaker Grill
  static const Color speakerGrillBackground = Color(0xFFE4D9C4);
  static const Color speakerHole = Color(0xFF25201A);
  static const Color speakerHoleShadow = Color(0xFF453D34);

  // Typography Colors
  static const Color textTitle = Color(0xFF152A3C);
  static const Color textLabel = Color(0xFF333333);
  static const Color textMuted = Color(0xFF7A6F5D);
  static const Color textAccentRed = Color(0xFFC04028);

  // Indicator LEDs
  static const Color ledPowerOn = Color(0xFFFF2A20);
  static const Color ledPowerGlow = Color(0xFFFF5247);
  static const Color ledPowerOff = Color(0xFF45100D);

  static const Color ledTapeOn = Color(0xFFFF9E0B);
  static const Color ledTapeGlow = Color(0xFFFFB83D);
  static const Color ledTapeOff = Color(0xFF42280A);

  static const Color ledRingBorder = Color(0xFF5A4F41);
  static const Color ledRingInner = Color(0xFF221C16);

  // Cassette Well (Internal Chamber)
  static const Color wellDarkBackground = Color(0xFF121110);
  static const Color wellChamber = Color(0xFF1E1B18);
  static const Color wellMetallicPin = Color(0xFF8A939E);
  static const Color wellMetallicHighlight = Color(0xFFD6DFE8);

  // Cassette Door
  static const Color doorFrame = Color(0xFFDDD2BC);
  static const Color doorGlassTint = Color(0x33101820);
  static const Color doorGlassBorder = Color(0x66FFFFFF);
  static const Color doorGoldText = Color(0xFFD8B97E);

  // Cassette Tape Cartridge
  static const Color tapeBody = Color(0xFF222325);
  static const Color tapeBodyBorder = Color(0xFF151617);
  static const Color tapeLabelBackground = Color(0xFFF3EBD9);
  static const Color tapeLabelBorder = Color(0xFFD2C5AC);
  static const Color tapeLabelRedLine = Color(0xFFB53D31);
  static const Color tapeLabelBlueText = Color(0xFF18314F);
  static const Color tapeMagneticRibbon = Color(0xFF4B3322);
  static const Color tapeReelWhite = Color(0xFFF4F0E6);
  static const Color tapeReelSpoke = Color(0xFFD8D2C2);
  static const Color tapeReelTeeth = Color(0xFF1A1A1A);

  // Counter Display
  static const Color counterBackground = Color(0xFF0F171F);
  static const Color counterText = Color(0xFF63D2FF);
  static const Color counterTextDim = Color(0xFF1C4258);
  static const Color counterLabel = Color(0xFF9E8B67);

  // Button Colors (Cream physical buttons)
  static const Color buttonKeyTop = Color(0xFFF7F2E4);
  static const Color buttonKeyBase = Color(0xFFD6CAAE);
  static const Color buttonKeyBevel = Color(0xFFBFB294);
  static const Color buttonKeyShadow = Color(0xFF6B614E);
  static const Color buttonIcon = Color(0xFF1E2E3E);
  static const Color buttonLabel = Color(0xFF28231D);

  // Auto-Rewind 찍찍이 Bar (Retro Dark Teal/Green)
  static const Color rewindBarTop = Color(0xFF2E6563);
  static const Color rewindBarBottom = Color(0xFF1B4240);
  static const Color rewindBarBorder = Color(0xFF133231);
  static const Color rewindBarGrip = Color(0xFF23504E);
  static const Color rewindBarGripShadow = Color(0xFF102827);
  static const Color rewindBarText = Color(0xFFEFF8F7);
  static const Color rewindBarSubText = Color(0xFFB2DAD8);

  // Gradients
  static const LinearGradient casingGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF5EFE0),
      Color(0xFFEDE4D1),
      Color(0xFFE2D8C0),
      Color(0xFFD8CDAF),
    ],
    stops: [0.0, 0.35, 0.7, 1.0],
  );

  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFDF7),
      Color(0xFFF2EADC),
      Color(0xFFE0D5BE),
    ],
  );

  static const LinearGradient rewindBarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF3B7C7A),
      Color(0xFF2D6361),
      Color(0xFF1D4543),
    ],
  );

  static const LinearGradient tapeCartridgeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF333538),
      Color(0xFF222325),
      Color(0xFF18191B),
    ],
  );
}
