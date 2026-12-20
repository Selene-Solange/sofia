import 'package:material_ui/material_ui.dart';

import '../../domain/wardrobe_style.dart';
import '../../l10n/textos.dart';
import '../../state/style_controller.dart';
import '../../theme/sofia_theme.dart';
import '../widgets/sofia_card.dart';

/// La lista de los cinco estilos. Marca el que está en uso y cambia de estilo al
/// tocar otro. Se usa en la solapa «Estilos» y en la hoja de la pastilla.
class StyleOptions extends StatelessWidget {
  const StyleOptions({super.key, required this.controller});

  final StyleController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final style in WardrobeStyle.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: StyleOptionTile(
              style: style,
              selected: controller.style == style,
              onTap: () => controller.select(style),
            ),
          ),
      ],
    );
  }
}

/// Una opción de estilo: su muestra de colores, su nombre y su descripción.
class StyleOptionTile extends StatelessWidget {
  const StyleOptionTile({super.key, required this.style, required this.selected, required this.onTap});

  final WardrobeStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    return SofiaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          StyleSwatch(style: style),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  style.label,
                  style: text.headlineMediumSerif.copyWith(color: palette[PaletteRole.onCard]),
                ),
                const SizedBox(height: 2),
                Text(
                  Textos.styleDescription(style),
                  style: text.bodySmall!.copyWith(color: palette[PaletteRole.cardMuted]),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (selected)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: palette[PaletteRole.accentSoft],
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                Textos.styleInUse,
                style: text.labelSmall!.copyWith(color: palette[PaletteRole.onAccentSoft]),
              ),
            )
          else
            Icon(Icons.radio_button_unchecked, color: palette[PaletteRole.muted]),
        ],
      ),
    );
  }
}

/// Una muestra de los colores de un estilo: su fondo, una tarjeta y el acento.
class StyleSwatch extends StatelessWidget {
  const StyleSwatch({super.key, required this.style});

  final WardrobeStyle style;

  @override
  Widget build(BuildContext context) {
    final palette = SofiaPalette.of(style);
    const radius = BorderRadius.all(Radius.circular(8));
    return Semantics(
      label: style.label,
      excludeSemantics: true,
      child: Container(
        width: 48,
        height: 64,
        decoration: BoxDecoration(color: palette[PaletteRole.background], borderRadius: radius, border: Border.all(color: palette[PaletteRole.cardBorder])),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: palette[PaletteRole.accent], shape: BoxShape.circle),
              ),
              const Spacer(),
              Container(
                height: 22,
                decoration: BoxDecoration(
                  color: palette[PaletteRole.garmentCard],
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  border: Border.all(color: palette[PaletteRole.garmentBorder]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
