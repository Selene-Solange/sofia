import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';

/// El conmutador «Frontal / Trasera» del panel de captura: elige a qué lado de
/// la prenda va la próxima foto. Los lados que ya tienen foto se marcan.
class SideToggle extends StatelessWidget {
  const SideToggle({
    super.key,
    required this.side,
    required this.draft,
    required this.busy,
    required this.onSelect,
    this.radius = 8,
    this.pill = false,
  });

  final GarmentSide side;
  final Draft draft;
  final bool busy;
  final ValueChanged<GarmentSide> onSelect;

  /// Radio de la pista; el de cada segmento es un poco menor.
  final double radius;

  /// Si los segmentos son una cápsula (el resto de los estilos) o un rectángulo
  /// redondeado (Elegance).
  final bool pill;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final trackRadius = pill ? BorderRadius.circular(999) : BorderRadius.circular(radius);
    final segmentRadius = pill ? BorderRadius.circular(999) : BorderRadius.circular(radius - 2);
    return Semantics(
      label: Textos.sideSelector,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: palette[PaletteRole.toggleTrack],
          border: Border.all(color: palette[PaletteRole.toggleBorder]),
          borderRadius: trackRadius,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: trackRadius,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final candidate in GarmentSide.values)
                  _Segment(
                    label: candidate.label,
                    selected: candidate == side,
                    hasPhoto: draft.has(candidate),
                    radius: segmentRadius,
                    style: text.labelSmall!,
                    foreground: candidate == side
                        ? palette[PaletteRole.onToggleActive]
                        : palette[PaletteRole.onToggleInactive],
                    background: palette[PaletteRole.toggleActive],
                    onTap: busy ? null : () => onSelect(candidate),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.hasPhoto,
    required this.radius,
    required this.style,
    required this.foreground,
    required this.background,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool hasPhoto;
  final BorderRadius radius;
  final TextStyle style;
  final Color foreground;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: hasPhoto ? Textos.sideReady(label) : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? background : Colors.transparent,
            borderRadius: radius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasPhoto) ...[
                Icon(Icons.check, size: 14, color: foreground),
                const SizedBox(width: 4),
              ],
              Text(label, style: style.copyWith(color: foreground)),
            ],
          ),
        ),
      ),
    );
  }
}
