import 'package:material_ui/material_ui.dart';

/// Las tipografías de los diseños: Newsreader para títulos y DM Sans para el
/// resto, con la escala de tamaños de Stitch.
abstract final class SofiaTypography {
  static const display = 'Newsreader';
  static const text = 'DM Sans';

  /// La escala completa, asignada a los roles de [TextTheme].
  static TextTheme textTheme(Color color) => TextTheme(
        displaySmall: _style(display, 28, 34, FontWeight.w500, letterSpacing: -0.42),
        headlineLarge: _style(display, 24, 30, FontWeight.w500, letterSpacing: -0.24),
        headlineMedium: _style(display, 20, 26, FontWeight.w500),
        // El título de la cabecera («Mi armario») es serif y negrita.
        titleLarge: _style(display, 20, 26, FontWeight.w700),
        headlineSmall: _style(text, 18, 24, FontWeight.w600),
        titleMedium: _style(text, 14, 20, FontWeight.w500, letterSpacing: 0.14),
        titleSmall: _style(text, 12, 16, FontWeight.w500, letterSpacing: 0.24),
        bodyLarge: _style(text, 16, 24, FontWeight.w400),
        bodyMedium: _style(text, 14, 20, FontWeight.w400),
        bodySmall: _style(text, 12, 16, FontWeight.w400),
        labelLarge: _style(text, 14, 20, FontWeight.w500, letterSpacing: 0.14),
        labelMedium: _style(text, 12, 16, FontWeight.w500, letterSpacing: 0.24),
        labelSmall: _style(text, 11, 14, FontWeight.w600, letterSpacing: 0.44),
      ).apply(bodyColor: color, displayColor: color);

  static TextStyle _style(
    String family,
    double size,
    double height,
    FontWeight weight, {
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
      );
}

/// Los nombres de la escala de Stitch sobre el tema vigente.
extension SofiaTextThemeX on TextTheme {
  /// `display-lg-mobile`: los títulos grandes en serif («Sofía», «Tu colección»).
  TextStyle get display => displaySmall!;

  /// `headline-lg`: título de sección principal en serif.
  TextStyle get headlineLargeSerif => headlineLarge!;

  /// `headline-md`: título de tarjeta en serif.
  TextStyle get headlineMediumSerif => headlineMedium!;

  /// `headline-sm`: título de sección y de tarjeta, sin serif.
  TextStyle get headlineSmallSans => headlineSmall!;
}

/// La escala de textos vigente.
extension SofiaTextContextX on BuildContext {
  TextTheme get sofiaText => Theme.of(this).textTheme;
}
