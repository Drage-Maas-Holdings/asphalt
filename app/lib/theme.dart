import 'package:material_ui/material_ui.dart';

/// The one blue seed colour both schemes come from.
const _seedColor = Color(0xFF2F6BE4);

/// The app's light Material 3 scheme, in the system font.
final lightTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: Brightness.light,
  ),
);

/// The app's dark Material 3 scheme, from the same seed and in the same font.
final darkTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: Brightness.dark,
  ),
);
