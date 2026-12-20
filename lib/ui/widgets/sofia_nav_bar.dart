import 'package:material_ui/material_ui.dart';

import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';

/// Las solapas de la app.
enum SofiaTab { wardrobe, styles, settings }

/// La barra inferior de los diseños: tres destinos, y el activo se ve como una
/// cápsula con el color de acento.
class SofiaNavBar extends StatelessWidget {
  const SofiaNavBar({super.key, required this.current, required this.onSelect});

  final SofiaTab current;
  final ValueChanged<SofiaTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette[PaletteRole.navBar],
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(18), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final tab in SofiaTab.values) _NavItem(tab: tab, selected: tab == current, onTap: () => onSelect(tab)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.tab, required this.selected, required this.onTap});

  final SofiaTab tab;
  final bool selected;
  final VoidCallback onTap;

  static const _labels = {
    SofiaTab.wardrobe: Textos.tabWardrobe,
    SofiaTab.styles: Textos.tabStyles,
    SofiaTab.settings: Textos.tabSettings,
  };

  static const _icons = {
    SofiaTab.wardrobe: Icons.checkroom,
    SofiaTab.styles: Icons.style_outlined,
    SofiaTab.settings: Icons.settings_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const radius = BorderRadius.all(Radius.circular(12));
    final foreground = selected ? palette[PaletteRole.navOnActive] : palette[PaletteRole.navInactive];
    final icon = tab == SofiaTab.styles && selected ? Icons.style : _icons[tab];
    return Semantics(
      button: true,
      selected: selected,
      label: _labels[tab],
      excludeSemantics: true,
      child: Material(
        color: selected ? palette[PaletteRole.navActive] : Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: foreground),
                const SizedBox(height: 2),
                Text(
                  _labels[tab]!,
                  style: context.sofiaText.labelSmall!.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
