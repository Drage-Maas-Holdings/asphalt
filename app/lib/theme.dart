import 'package:material_ui/material_ui.dart';

/// The app's light theme: a pale blue-grey background, white rounded cards, a blue accent,
/// pill choices and the bundled Nunito font. There is no dark theme.
final asphaltTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2F6BE4)),
  scaffoldBackgroundColor: const Color(0xFFEDF1F7),
  fontFamily: 'Nunito',
  appBarTheme: const AppBarThemeData(
    backgroundColor: Color(0xFFEDF1F7),
    foregroundColor: Color(0xFF1B2430),
    elevation: 0,
    centerTitle: false,
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
  chipTheme: ChipThemeData(
    shape: const StadiumBorder(),
    backgroundColor: Colors.white,
    selectedColor: const Color(0xFF2F6BE4),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    side: const BorderSide(color: Color(0xFFDCE3EE)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);
