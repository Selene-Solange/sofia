import 'package:material_ui/material_ui.dart';

import '../../domain/wardrobe_style.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';
import '../../theme/stitch_tokens.dart';

/// La cabecera de las pantallas: el botón del armario, el título y las acciones.
///
/// El botón del armario vuelve a esa solapa (o al comienzo si ya se está ahí).
/// Cada estilo acomoda el título a su manera: Elegance, Muse y Natural ponen
/// «Sofía» como anteítulo; Noir agranda «Sofía» y deja «Mi armario» abajo.
class SofiaHeader extends StatelessWidget {
  const SofiaHeader({
    super.key,
    required this.style,
    required this.title,
    required this.onWardrobe,
    required this.wardrobeTooltip,
    this.actions = const [],
  });

  final WardrobeStyle style;

  /// El título de la pantalla; para el armario es [Textos.wardrobeTitle].
  final String title;
  final VoidCallback onWardrobe;

  /// Lo que hace el botón del armario en esta pantalla.
  final String wardrobeTooltip;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final bigSofia = style == WardrobeStyle.noir && title == Textos.wardrobeTitle;
    final iconButton = Semantics(
      button: true,
      label: wardrobeTooltip,
      excludeSemantics: true,
      child: IconButton(
        tooltip: wardrobeTooltip,
        onPressed: onWardrobe,
        style: IconButton.styleFrom(
          backgroundColor: style == WardrobeStyle.noir ? Stitch.primaryContainer : Colors.transparent,
          foregroundColor: style == WardrobeStyle.noir ? Stitch.primaryFixed : palette[PaletteRole.onBackground],
        ),
        icon: const Icon(Icons.checkroom),
      ),
    );
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bigSofia) ...[
          Text(Textos.appTitle, style: text.display.copyWith(fontWeight: FontWeight.w700, height: 1)),
          const SizedBox(height: 4),
          Text(title, style: _eyebrowStyle(context)),
        ] else ...[
          Text(
            Textos.appTitle,
            style: _eyebrowStyle(context).copyWith(
              color: style == WardrobeStyle.noir ? palette[PaletteRole.muted] : palette[PaletteRole.onBackground],
            ),
          ),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.titleLarge!.copyWith(color: palette[PaletteRole.onBackground]),
          ),
        ],
      ],
    );
    return Container(
      color: palette[PaletteRole.header],
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            iconButton,
            const SizedBox(width: 12),
            Expanded(child: titleBlock),
            ...actions,
          ],
        ),
      ),
    );
  }

  TextStyle _eyebrowStyle(BuildContext context) => context.sofiaText.labelSmall!.copyWith(
        color: context.palette[PaletteRole.muted],
        letterSpacing: 0.84,
      );
}

/// La pastilla de la cabecera que muestra el estilo en uso y permite cambiarlo.
class StylePill extends StatelessWidget {
  const StylePill({super.key, required this.style, required this.onTap});

  final WardrobeStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final withChevron = style != WardrobeStyle.elegance && style != WardrobeStyle.natural;
    final foreground = style == WardrobeStyle.bloom
        ? Stitch.onSecondaryFixedVariant
        : palette[PaletteRole.onPill];
    return Semantics(
      button: true,
      label: Textos.changeStyle,
      excludeSemantics: true,
      child: Tooltip(
        message: Textos.changeStyle,
        child: Material(
          color: palette[PaletteRole.pill],
          shape: StadiumBorder(side: BorderSide(color: palette[PaletteRole.pillBorder])),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (style == WardrobeStyle.bloom)
                    Icon(Icons.spa_outlined, size: 16, color: foreground)
                  else
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: palette[PaletteRole.pillDot],
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  const SizedBox(width: 6),
                  Text(
                    Textos.stylePill(style),
                    style: context.sofiaText.labelMedium!.copyWith(color: foreground),
                  ),
                  if (withChevron) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.expand_more, size: 16, color: foreground),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El botón de búsqueda de la cabecera.
class SearchButton extends StatelessWidget {
  const SearchButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return IconButton(
      tooltip: Textos.search,
      onPressed: onTap,
      color: palette[PaletteRole.onBackground],
      icon: const Icon(Icons.search),
    );
  }
}
