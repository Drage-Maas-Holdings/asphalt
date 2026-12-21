import 'package:material_ui/material_ui.dart';

/// The one teal seed colour both schemes come from.
const _seedColor = Color(0xFF087A64);

/// The green in the app's logo, used for the app bar, the primary buttons and the step
/// progress bar.
const asphaltGreen = Color(0xFF00BF63);

/// The app's light Material 3 scheme, in the system font.
final lightTheme = _theme(Brightness.light);

/// The app's dark Material 3 scheme, from the same seed and in the same font.
final darkTheme = _theme(Brightness.dark);

/// Builds a theme from the seed. It sets component shapes and sizes only, and takes every
/// colour from a role of the scheme.
ThemeData _theme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: brightness,
  );
  const buttonLabel = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );
  final accentForeground = brightness == Brightness.light
      ? Colors.black
      : asphaltGreen;
  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: scheme.outlineVariant),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: asphaltGreen,
        foregroundColor: Colors.black,
        minimumSize: const Size.fromHeight(50),
        shape: buttonShape,
        textStyle: buttonLabel,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accentForeground,
        side: const BorderSide(color: asphaltGreen, width: 1.5),
        minimumSize: const Size.fromHeight(50),
        shape: buttonShape,
        textStyle: buttonLabel,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,
      border: inputBorder,
      enabledBorder: inputBorder,
      floatingLabelBehavior: FloatingLabelBehavior.never,
    ),
  );
}
