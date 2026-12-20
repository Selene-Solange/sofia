import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../domain/wardrobe_style.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';
import 'side_toggle.dart';
import 'sofia_card.dart';

/// El panel «Agregar prenda»: elige el lado de la prenda y saca la foto con la
/// cámara o la elige de la galería. Es el mismo panel en los cinco estilos; lo
/// que cambia es el título, la ayuda y los colores de la paleta.
class CapturePanel extends StatelessWidget {
  const CapturePanel({
    super.key,
    required this.style,
    required this.side,
    required this.draft,
    required this.busy,
    required this.onSide,
    required this.onCapture,
  });

  final WardrobeStyle style;
  final GarmentSide side;
  final Draft draft;
  final bool busy;
  final ValueChanged<GarmentSide> onSide;
  final ValueChanged<PhotoOrigin> onCapture;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final hint = Textos.captureHint(style);
    final titleStyle = switch (style) {
      WardrobeStyle.elegance => text.display,
      WardrobeStyle.noir => text.headlineMediumSerif,
      _ => text.headlineSmallSans,
    };
    final hintStyle = text.bodySmall!.copyWith(color: palette[PaletteRole.cardMuted]);

    return SofiaCard(
      busy: busy,
      padding: const EdgeInsets.all(16),
      shadow: style == WardrobeStyle.bloom || style == WardrobeStyle.muse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (style == WardrobeStyle.elegance) ...[
                      Text(Textos.addGarmentEyebrow,
                          style: text.labelSmall!.copyWith(color: palette[PaletteRole.accent], letterSpacing: 0.62)),
                      const SizedBox(height: 4),
                    ],
                    if (style == WardrobeStyle.muse)
                      Row(
                        children: [
                          Icon(Icons.add_circle_outline, size: 20, color: palette[PaletteRole.accent]),
                          const SizedBox(width: 8),
                          Text(Textos.addGarment, style: titleStyle),
                        ],
                      )
                    else if (style == WardrobeStyle.bloom)
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: palette[PaletteRole.accent],
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(Textos.addGarment, style: titleStyle),
                        ],
                      )
                    else
                      Text(Textos.addGarment, style: titleStyle),
                    if (hint.isNotEmpty && style != WardrobeStyle.elegance) ...[
                      const SizedBox(height: 4),
                      Text(hint, style: hintStyle),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SideToggle(
                side: side,
                draft: draft,
                busy: busy,
                onSelect: onSide,
                pill: style != WardrobeStyle.elegance,
              ),
            ],
          ),
          if (hint.isNotEmpty && style == WardrobeStyle.elegance) ...[
            const SizedBox(height: 16),
            Text(hint, style: hintStyle),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CaptureButton(
                  label: Textos.camera,
                  icon: Icons.photo_camera_outlined,
                  primary: true,
                  busy: busy,
                  onTap: () => onCapture(PhotoOrigin.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CaptureButton(
                  label: Textos.gallery,
                  icon: Icons.photo_library_outlined,
                  primary: false,
                  busy: busy,
                  onTap: () => onCapture(PhotoOrigin.gallery),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Un botón de captura: «Cámara» es el principal y «Galería» el secundario.
class CaptureButton extends StatelessWidget {
  const CaptureButton({
    super.key,
    required this.label,
    required this.icon,
    required this.primary,
    required this.busy,
    required this.onTap,
  });

  final String label;
  final IconData icon;

  /// Si es el botón principal (Cámara) o el secundario (Galería).
  final bool primary;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final radius = BorderRadius.circular(SofiaTheme.cardRadius);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: primary
          ? BorderSide.none
          : BorderSide(color: palette[PaletteRole.captureSecondaryBorder]),
    );
    return Semantics(
      button: true,
      enabled: !busy,
      child: Material(
        color: primary ? palette[PaletteRole.capturePrimary] : palette[PaletteRole.captureSecondary],
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onTap,
          child: SizedBox(
            height: SofiaTheme.buttonHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: busy
                        ? CircularProgressIndicator(
                            strokeWidth: 2,
                            color: primary
                                ? palette[PaletteRole.onCapturePrimary]
                                : palette[PaletteRole.onCaptureSecondary],
                          )
                        : Icon(
                            icon,
                            size: 20,
                            color: primary
                                ? palette[PaletteRole.onCapturePrimary]
                                : palette[PaletteRole.onCaptureSecondary],
                          ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge!.copyWith(color: 
                        primary ? palette[PaletteRole.onCapturePrimary] : palette[PaletteRole.onCaptureSecondary],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
