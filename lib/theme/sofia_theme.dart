import 'package:material_ui/material_ui.dart';

import '../domain/wardrobe_style.dart';
import 'sofia_text.dart';
import 'stitch_tokens.dart';

export 'sofia_text.dart';

/// Los roles en los que cada estilo usa la paleta de Stitch. Un mismo rol
/// cambia de token según el diseño: por ejemplo, el botón de la cámara es
/// oscuro en Elegance y claro en Noir.
enum PaletteRole {
  background,
  header,
  onBackground,
  muted,
  accent,
  onAccent,
  accentSoft,
  onAccentSoft,
  card,
  onCard,
  cardMuted,
  cardBorder,
  garmentCard,
  onGarmentCard,
  garmentMuted,
  garmentBorder,
  well,
  capturePrimary,
  onCapturePrimary,
  captureSecondary,
  onCaptureSecondary,
  captureSecondaryBorder,
  toggleTrack,
  toggleBorder,
  toggleActive,
  onToggleActive,
  onToggleInactive,
  pill,
  onPill,
  pillBorder,
  pillDot,
  navBar,
  navActive,
  navOnActive,
  navInactive,
}

/// La paleta de un estilo, disponible desde el tema:
/// `Theme.of(context).extension<SofiaPalette>()!`.
class SofiaPalette extends ThemeExtension<SofiaPalette> {
  /// [colors] trae un color para cada [PaletteRole].
  const SofiaPalette(this.colors);

  final Map<PaletteRole, Color> colors;

  Color operator [](PaletteRole role) => colors[role]!;

  @override
  SofiaPalette copyWith() => this;

  @override
  SofiaPalette lerp(covariant ThemeExtension<SofiaPalette>? other, double t) {
    if (other is! SofiaPalette) return this;
    return SofiaPalette({
      for (final role in PaletteRole.values)
        role: Color.lerp(this[role], other[role], t)!,
    });
  }

  /// La paleta de cada estilo.
  static SofiaPalette of(WardrobeStyle style) => switch (style) {
        WardrobeStyle.elegance => elegance,
        WardrobeStyle.noir => noir,
        WardrobeStyle.bloom => bloom,
        WardrobeStyle.muse => muse,
        WardrobeStyle.natural => natural,
      };

  // Los diseños pintan varios colores con transparencia (Tailwind `/40`,
  // `/70`…). Dart no puede calcularlos en tiempo de compilación, así que acá
  // están ya mezclados con su fondo.
  static const _secondaryContainer40 = Color(0x66FEA589); // secondary-container al 40 %
  static const _outlineVariant30 = Color(0x4DD0C4BE); // outline-variant al 30 %
  static const _outlineVariant40 = Color(0x66D0C4BE); // outline-variant al 40 %
  static const _outline20 = Color(0x337E7570); // outline al 20 %
  static const _outline30 = Color(0x4D7E7570); // outline al 30 %
  static const _bloomCard = Color(0xFFFDEDE6); // secondary-fixed al 40 % sobre surface
  static const _museAccentSoft = Color(0xFFFCD7CA); // secondary-container al 40 % sobre surface
  static const _naturalAccentSoft = Color(0xFFEDF2E6); // tertiary-fixed al 40 % sobre surface
  static const _noirHeader = Color(0xFF2B2C29); // inverse-surface al 90 % sobre negro
  static const _noirCard = Color(0xFF222220); // inverse-surface al 70 % sobre negro
  static const _noirGarmentCard = Color(0xFF1B1817); // primary-container al 90 % sobre negro
  static const _noirNavBar = Color(0xFF2E2F2C); // inverse-surface al 95 % sobre negro

  static const elegance = SofiaPalette({
    PaletteRole.background: Stitch.surface,
    PaletteRole.header: Stitch.surface,
    PaletteRole.onBackground: Stitch.onSurface,
    PaletteRole.muted: Stitch.onSurfaceVariant,
    PaletteRole.accent: Stitch.secondary,
    PaletteRole.onAccent: Stitch.onSecondary,
    PaletteRole.accentSoft: _secondaryContainer40,
    PaletteRole.onAccentSoft: Stitch.onSecondaryContainer,
    PaletteRole.card: Stitch.surfaceContainerLowest,
    PaletteRole.onCard: Stitch.onSurface,
    PaletteRole.cardMuted: Stitch.onSurfaceVariant,
    PaletteRole.cardBorder: _outlineVariant30,
    PaletteRole.garmentCard: Stitch.surfaceContainerLowest,
    PaletteRole.onGarmentCard: Stitch.onSurface,
    PaletteRole.garmentMuted: Stitch.onSurfaceVariant,
    PaletteRole.garmentBorder: _outlineVariant30,
    PaletteRole.well: Stitch.surfaceContainerLow,
    PaletteRole.capturePrimary: Stitch.primaryContainer,
    PaletteRole.onCapturePrimary: Stitch.onPrimary,
    PaletteRole.captureSecondary: Stitch.surfaceContainerLowest,
    PaletteRole.onCaptureSecondary: Stitch.onSurface,
    PaletteRole.captureSecondaryBorder: _outlineVariant30,
    PaletteRole.toggleTrack: Stitch.surfaceContainerLow,
    PaletteRole.toggleBorder: _outlineVariant30,
    PaletteRole.toggleActive: Stitch.primaryContainer,
    PaletteRole.onToggleActive: Stitch.onPrimary,
    PaletteRole.onToggleInactive: Stitch.onSurfaceVariant,
    PaletteRole.pill: Stitch.surfaceContainerLow,
    PaletteRole.onPill: Stitch.onSurface,
    PaletteRole.pillBorder: _outlineVariant40,
    PaletteRole.pillDot: Stitch.secondary,
    PaletteRole.navBar: Stitch.surfaceContainer,
    PaletteRole.navActive: Stitch.secondaryContainer,
    PaletteRole.navOnActive: Stitch.onSecondaryContainer,
    PaletteRole.navInactive: Stitch.onSurfaceVariant,
  });

  static const noir = SofiaPalette({
    PaletteRole.background: Stitch.primary,
    PaletteRole.header: _noirHeader,
    PaletteRole.onBackground: Stitch.inverseOnSurface,
    PaletteRole.muted: Stitch.primaryFixedDim,
    PaletteRole.accent: Stitch.secondaryFixed,
    PaletteRole.onAccent: Stitch.onSecondaryFixedVariant,
    PaletteRole.accentSoft: Stitch.inverseSurface,
    PaletteRole.onAccentSoft: Stitch.secondaryFixed,
    PaletteRole.card: _noirCard,
    PaletteRole.onCard: Stitch.primaryFixed,
    PaletteRole.cardMuted: Stitch.onPrimaryContainer,
    PaletteRole.cardBorder: _outline20,
    PaletteRole.garmentCard: _noirGarmentCard,
    PaletteRole.onGarmentCard: Stitch.inverseOnSurface,
    PaletteRole.garmentMuted: Stitch.onPrimaryContainer,
    PaletteRole.garmentBorder: _outline20,
    PaletteRole.well: Stitch.primary,
    PaletteRole.capturePrimary: Stitch.primaryFixed,
    PaletteRole.onCapturePrimary: Stitch.onPrimaryFixed,
    PaletteRole.captureSecondary: Stitch.primaryContainer,
    PaletteRole.onCaptureSecondary: Stitch.primaryFixed,
    PaletteRole.captureSecondaryBorder: _outline30,
    PaletteRole.toggleTrack: Stitch.primaryContainer,
    PaletteRole.toggleBorder: _outline20,
    PaletteRole.toggleActive: Stitch.primaryFixed,
    PaletteRole.onToggleActive: Stitch.onPrimaryFixed,
    PaletteRole.onToggleInactive: Stitch.onPrimaryContainer,
    PaletteRole.pill: Stitch.primaryContainer,
    PaletteRole.onPill: Stitch.primaryFixed,
    PaletteRole.pillBorder: _outline30,
    PaletteRole.pillDot: Stitch.secondaryFixed,
    PaletteRole.navBar: _noirNavBar,
    PaletteRole.navActive: Stitch.secondary,
    PaletteRole.navOnActive: Stitch.onSecondary,
    PaletteRole.navInactive: Stitch.surfaceVariant,
  });

  static const bloom = SofiaPalette({
    PaletteRole.background: Stitch.surface,
    PaletteRole.header: Stitch.surface,
    PaletteRole.onBackground: Stitch.onSurface,
    PaletteRole.muted: Stitch.onSurfaceVariant,
    PaletteRole.accent: Stitch.secondary,
    PaletteRole.onAccent: Stitch.onSecondary,
    PaletteRole.accentSoft: _bloomCard,
    PaletteRole.onAccentSoft: Stitch.onSecondaryFixedVariant,
    PaletteRole.card: _bloomCard,
    PaletteRole.onCard: Stitch.onSurface,
    PaletteRole.cardMuted: Stitch.onSurfaceVariant,
    PaletteRole.cardBorder: _outlineVariant40,
    PaletteRole.garmentCard: Stitch.surfaceContainerLowest,
    PaletteRole.onGarmentCard: Stitch.onSurface,
    PaletteRole.garmentMuted: Stitch.onSurfaceVariant,
    PaletteRole.garmentBorder: _outlineVariant40,
    PaletteRole.well: Stitch.surfaceContainerLow,
    PaletteRole.capturePrimary: Stitch.surfaceContainerLowest,
    PaletteRole.onCapturePrimary: Stitch.onSurface,
    PaletteRole.captureSecondary: Stitch.surfaceContainerLowest,
    PaletteRole.onCaptureSecondary: Stitch.onSurface,
    PaletteRole.captureSecondaryBorder: _outlineVariant40,
    PaletteRole.toggleTrack: Stitch.surfaceContainerLow,
    PaletteRole.toggleBorder: _outlineVariant40,
    PaletteRole.toggleActive: Stitch.surfaceContainerLowest,
    PaletteRole.onToggleActive: Stitch.onSurface,
    PaletteRole.onToggleInactive: Stitch.onSurfaceVariant,
    PaletteRole.pill: Stitch.secondaryFixed,
    PaletteRole.onPill: Stitch.onSecondaryFixedVariant,
    PaletteRole.pillBorder: Stitch.secondaryFixed,
    PaletteRole.pillDot: Stitch.secondary,
    PaletteRole.navBar: Stitch.surfaceContainer,
    PaletteRole.navActive: Stitch.secondaryContainer,
    PaletteRole.navOnActive: Stitch.onSecondaryContainer,
    PaletteRole.navInactive: Stitch.onSurfaceVariant,
  });

  static const muse = SofiaPalette({
    PaletteRole.background: Stitch.surface,
    PaletteRole.header: Stitch.surface,
    PaletteRole.onBackground: Stitch.onSurface,
    PaletteRole.muted: Stitch.onSurfaceVariant,
    PaletteRole.accent: Stitch.secondary,
    PaletteRole.onAccent: Stitch.onSecondary,
    PaletteRole.accentSoft: _museAccentSoft,
    PaletteRole.onAccentSoft: Stitch.onSecondaryContainer,
    PaletteRole.card: Stitch.surfaceContainerLowest,
    PaletteRole.onCard: Stitch.onSurface,
    PaletteRole.cardMuted: Stitch.onSurfaceVariant,
    PaletteRole.cardBorder: _outlineVariant40,
    PaletteRole.garmentCard: Stitch.surfaceContainerLowest,
    PaletteRole.onGarmentCard: Stitch.onSurface,
    PaletteRole.garmentMuted: Stitch.onSurfaceVariant,
    PaletteRole.garmentBorder: _outlineVariant40,
    PaletteRole.well: Stitch.surfaceContainerLow,
    PaletteRole.capturePrimary: Stitch.primaryContainer,
    PaletteRole.onCapturePrimary: Stitch.onPrimary,
    PaletteRole.captureSecondary: Stitch.surfaceContainerLow,
    PaletteRole.onCaptureSecondary: Stitch.onSurface,
    PaletteRole.captureSecondaryBorder: _outlineVariant40,
    PaletteRole.toggleTrack: Stitch.surfaceContainer,
    PaletteRole.toggleBorder: Stitch.surfaceContainer,
    PaletteRole.toggleActive: Stitch.primaryContainer,
    PaletteRole.onToggleActive: Stitch.onPrimary,
    PaletteRole.onToggleInactive: Stitch.onSurfaceVariant,
    PaletteRole.pill: Stitch.surfaceContainerHigh,
    PaletteRole.onPill: Stitch.onSurface,
    PaletteRole.pillBorder: Stitch.surfaceContainerHigh,
    PaletteRole.pillDot: Stitch.secondary,
    PaletteRole.navBar: Stitch.surface,
    PaletteRole.navActive: Stitch.secondaryContainer,
    PaletteRole.navOnActive: Stitch.onSecondaryContainer,
    PaletteRole.navInactive: Stitch.onSurfaceVariant,
  });

  static const natural = SofiaPalette({
    PaletteRole.background: Stitch.surface,
    PaletteRole.header: Stitch.surface,
    PaletteRole.onBackground: Stitch.onSurface,
    PaletteRole.muted: Stitch.onSurfaceVariant,
    PaletteRole.accent: Stitch.onTertiaryFixedVariant,
    PaletteRole.onAccent: Stitch.onSecondary,
    PaletteRole.accentSoft: _naturalAccentSoft,
    PaletteRole.onAccentSoft: Stitch.onTertiaryFixedVariant,
    PaletteRole.card: Stitch.surfaceContainerLow,
    PaletteRole.onCard: Stitch.onSurface,
    PaletteRole.cardMuted: Stitch.onSurfaceVariant,
    PaletteRole.cardBorder: _outlineVariant40,
    PaletteRole.garmentCard: Stitch.surfaceContainerLowest,
    PaletteRole.onGarmentCard: Stitch.onSurface,
    PaletteRole.garmentMuted: Stitch.onSurfaceVariant,
    PaletteRole.garmentBorder: _outlineVariant40,
    PaletteRole.well: Stitch.surfaceContainerLow,
    PaletteRole.capturePrimary: Stitch.primaryContainer,
    PaletteRole.onCapturePrimary: Stitch.onPrimary,
    PaletteRole.captureSecondary: Stitch.surfaceContainerLowest,
    PaletteRole.onCaptureSecondary: Stitch.onSurface,
    PaletteRole.captureSecondaryBorder: _outlineVariant40,
    PaletteRole.toggleTrack: Stitch.surfaceContainerHigh,
    PaletteRole.toggleBorder: _outlineVariant40,
    PaletteRole.toggleActive: Stitch.tertiaryFixed,
    PaletteRole.onToggleActive: Stitch.onTertiaryFixedVariant,
    PaletteRole.onToggleInactive: Stitch.onSurfaceVariant,
    PaletteRole.pill: Stitch.tertiaryFixed,
    PaletteRole.onPill: Stitch.onTertiaryFixedVariant,
    PaletteRole.pillBorder: Stitch.tertiaryFixed,
    PaletteRole.pillDot: Stitch.onTertiaryFixedVariant,
    PaletteRole.navBar: Stitch.surface,
    PaletteRole.navActive: Stitch.secondaryContainer,
    PaletteRole.navOnActive: Stitch.onSecondaryContainer,
    PaletteRole.navInactive: Stitch.onSurfaceVariant,
  });
}

/// El tema Material de cada estilo, con su paleta adjunta.
abstract final class SofiaTheme {
  static const pageWidth = 600.0;
  static const gutter = 12.0;
  static const margin = 20.0;
  static const cardRadius = 12.0;
  static const buttonHeight = 48.0;

  static ThemeData data(WardrobeStyle style) {
    final palette = SofiaPalette.of(style);
    final dark = style == WardrobeStyle.noir;
    final scheme = (dark ? _noirScheme(palette) : _lightScheme(palette));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette[PaletteRole.background],
      fontFamily: SofiaTypography.text,
      textTheme: SofiaTypography.textTheme(palette[PaletteRole.onBackground]),
      extensions: [palette],
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: SofiaTypography.text,
          fontSize: 14,
          color: scheme.onInverseSurface,
        ),
      ),
      dividerTheme: DividerThemeData(color: palette[PaletteRole.cardBorder], space: 1),
    );
  }

  static ColorScheme _lightScheme(SofiaPalette palette) => ColorScheme(
        brightness: Brightness.light,
        primary: palette[PaletteRole.accent],
        onPrimary: palette[PaletteRole.onAccent],
        primaryContainer: Stitch.primaryContainer,
        onPrimaryContainer: Stitch.primaryFixed,
        secondary: Stitch.secondary,
        onSecondary: Stitch.onSecondary,
        secondaryContainer: Stitch.secondaryContainer,
        onSecondaryContainer: Stitch.onSecondaryContainer,
        error: Stitch.error,
        onError: Stitch.onError,
        errorContainer: Stitch.errorContainer,
        onErrorContainer: Stitch.onErrorContainer,
        surface: palette[PaletteRole.background],
        onSurface: palette[PaletteRole.onBackground],
        onSurfaceVariant: palette[PaletteRole.muted],
        outline: Stitch.outline,
        outlineVariant: Stitch.outlineVariant,
        surfaceContainerLowest: Stitch.surfaceContainerLowest,
        surfaceContainerLow: Stitch.surfaceContainerLow,
        surfaceContainer: Stitch.surfaceContainer,
        surfaceContainerHigh: Stitch.surfaceContainerHigh,
        surfaceContainerHighest: Stitch.surfaceContainerHighest,
        inverseSurface: Stitch.inverseSurface,
        onInverseSurface: Stitch.inverseOnSurface,
        inversePrimary: Stitch.primaryFixedDim,
      );

  static ColorScheme _noirScheme(SofiaPalette palette) => const ColorScheme(
        brightness: Brightness.dark,
        primary: Stitch.primaryFixed,
        onPrimary: Stitch.onPrimaryFixed,
        primaryContainer: Stitch.primaryContainer,
        onPrimaryContainer: Stitch.primaryFixed,
        secondary: Stitch.secondaryFixed,
        onSecondary: Stitch.onSecondaryFixedVariant,
        secondaryContainer: Stitch.secondary,
        onSecondaryContainer: Stitch.secondaryFixed,
        error: Color(0xFFFFB4AB),
        onError: Color(0xFF690005),
        errorContainer: Color(0xFF93000A),
        onErrorContainer: Color(0xFFFFDAD6),
        surface: Stitch.primary,
        onSurface: Stitch.inverseOnSurface,
        onSurfaceVariant: Stitch.primaryFixedDim,
        outline: Stitch.onPrimaryContainer,
        outlineVariant: Stitch.primaryFixedDim,
        surfaceContainerLowest: Stitch.primary,
        surfaceContainerLow: Color(0xFF0F0E0D),
        surfaceContainer: Stitch.primaryContainer,
        surfaceContainerHigh: Color(0xFF262321),
        surfaceContainerHighest: Stitch.inverseSurface,
        inverseSurface: Stitch.inverseOnSurface,
        onInverseSurface: Stitch.onSurface,
        inversePrimary: Stitch.primary,
      );
}

/// La paleta del tema vigente.
extension SofiaPaletteContextX on BuildContext {
  SofiaPalette get palette => Theme.of(this).extension<SofiaPalette>()!;
}
