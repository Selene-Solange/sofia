import 'package:flutter/painting.dart';

/// La paleta de tokens Material 3 que comparten los cinco diseños de Stitch
/// (`work/stitch/{0,2,3,4,5}.html`). Cada estilo decide qué token usa en cada
/// rol; ver `SofiaPalette`.
abstract final class Stitch {
  static const background = Color(0xFFFBF9F5);
  static const surface = Color(0xFFFBF9F5);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF5F3EF);
  static const surfaceContainer = Color(0xFFF0EEEA);
  static const surfaceContainerHigh = Color(0xFFEAE8E4);
  static const surfaceContainerHighest = Color(0xFFE4E2DE);
  static const surfaceVariant = Color(0xFFE4E2DE);
  static const onSurface = Color(0xFF1B1C1A);
  static const onSurfaceVariant = Color(0xFF4D4540);
  static const outline = Color(0xFF7E7570);
  static const outlineVariant = Color(0xFFD0C4BE);

  static const primary = Color(0xFF000000);
  static const primaryContainer = Color(0xFF1E1B19);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimaryContainer = Color(0xFF888380);
  static const primaryFixed = Color(0xFFE9E1DD);
  static const onPrimaryFixed = Color(0xFF1E1B19);
  static const primaryFixedDim = Color(0xFFCCC5C2);

  static const secondary = Color(0xFF904B34);
  static const secondaryContainer = Color(0xFFFEA589);
  static const onSecondary = Color(0xFFFFFFFF);
  static const onSecondaryContainer = Color(0xFF783923);
  static const secondaryFixed = Color(0xFFFFDBD0);
  static const onSecondaryFixedVariant = Color(0xFF73341F);

  static const tertiaryFixed = Color(0xFFD9E7D0);
  static const onTertiaryFixedVariant = Color(0xFF3E4A39);

  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onError = Color(0xFFFFFFFF);
  static const onErrorContainer = Color(0xFF93000A);

  static const inverseSurface = Color(0xFF30312E);
  static const inverseOnSurface = Color(0xFFF2F0EC);
}
