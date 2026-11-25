import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  /// Flipped by the root widget from the saved appearance and the system.
  static bool dark = false;

  /// Sanctuary (Pray mode) forces the dark candlelit palette while it is on.
  static bool sanctuary = false;

  static const Color paperLight = Color(0xFFFDFCF9);
  static const Color paperDark = Color(0xFF1C1A17);
  static const Color ivoryLight = Color(0xFFF7F4ED);
  static const Color ivoryDark = Color(0xFF26231E);
  static const Color hairlineLight = Color(0xFFE8E3D8);
  static const Color hairlineDark = Color(0xFF3A342C);
  static const Color inkLight = Color(0xFF2B2A28);
  static const Color inkDark = Color(0xFFF4F0E6);
  static const Color inkSoftLight = Color(0xFF4A4844);
  static const Color inkSoftDark = Color(0xFFE4DCCB);
  static const Color greyWarmLight = Color(0xFF8A857C);
  static const Color greyWarmDark = Color(0xFFC8BBA6);
  static const Color giltLight = Color(0xFFB8952F);
  static const Color giltDark = Color(0xFFE0C36A);
  static const Color hairlineDeepLight = Color(0xFFC9C3B6);
  static const Color hairlineDeepDark = Color(0xFF5A5348);

  static const Color swipeRemove = Color(0xFFB4635A);
  static const Color washWarm = Color(0xFFE8A94E);
  static const Color flameCore = Color(0xFFF8E3AE);
  static const Color flameEdge = Color(0xFFE8A94E);
  static const Color wick = Color(0xFF3A322A);
  static const Color liftShadow = Color(0x0F000000);

  static const Color seasonOrdinaryLight = Color(0xFF5F7D62);
  static const Color seasonAdventLight = Color(0xFF7E6F9E);
  static const Color seasonChristmasLight = Color(0xFFB8952F);
  static const Color seasonPentecostLight = Color(0xFFA85A52);
  static const Color seasonGaudeteLight = Color(0xFFC08A97);
  static const Color seasonLentLight = Color(0xFF6B5E85);
  static const Color seasonEasterLight = Color(0xFFCBA646);

  static Color get paper => dark ? paperDark : paperLight;
  static Color get ivory => dark ? ivoryDark : ivoryLight;
  static Color get hairline => dark ? hairlineDark : hairlineLight;
  static Color get ink => dark ? inkDark : inkLight;
  static Color get inkSoft => dark ? inkSoftDark : inkSoftLight;
  static Color get greyWarm => dark ? greyWarmDark : greyWarmLight;
  static Color get gilt => dark ? giltDark : giltLight;
  static Color get hairlineDeep => dark ? hairlineDeepDark : hairlineDeepLight;

  static Color get seasonOrdinary => _season(seasonOrdinaryLight);
  static Color get seasonAdvent => _season(seasonAdventLight);
  static Color get seasonChristmas => _season(seasonChristmasLight);
  static Color get seasonPentecost => _season(seasonPentecostLight);
  static Color get seasonGaudete => _season(seasonGaudeteLight);
  static Color get seasonLent => _season(seasonLentLight);
  static Color get seasonEaster => _season(seasonEasterLight);

  static Color _season(Color light) =>
      dark ? Color.lerp(light, inkDark, 0.45)! : light;

  static const Map<String, Color> seasons = <String, Color>{
    'ordinary_time': seasonOrdinaryLight,
    'advent': seasonAdventLight,
    'christmas': seasonChristmasLight,
    'lent': seasonLentLight,
    'easter': seasonEasterLight,
    'pentecost': seasonPentecostLight,
    'gaudete': seasonGaudeteLight,
  };

  static Color seasonColor(String? key) => _season(seasons[key] ?? seasonOrdinaryLight);

  static Color seasonWash(String? key) =>
      Color.alphaBlend(seasonColor(key).withValues(alpha: 0.12), paper);
}
