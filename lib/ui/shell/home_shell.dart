import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../domain/wardrobe_style.dart';
import '../../l10n/textos.dart';
import '../../state/style_controller.dart';
import '../../state/wardrobe_controller.dart';
import '../search/garment_search.dart';
import '../settings/settings_screen.dart';
import '../styles/styles_screen.dart';
import '../viewer/garment_viewer_screen.dart';
import '../wardrobe/wardrobe_screen.dart';
import '../widgets/sofia_header.dart';
import '../widgets/sofia_nav_bar.dart';

/// La pantalla principal: la cabecera, la solapa activa y la barra inferior.
/// También muestra los avisos del armario (una foto recuperada, un error).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.styles, required this.wardrobe});

  final StyleController styles;
  final WardrobeController wardrobe;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  var _tab = SofiaTab.wardrobe;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.wardrobe.addListener(_showNotice);
  }

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.wardrobe != widget.wardrobe) {
      oldWidget.wardrobe.removeListener(_showNotice);
      widget.wardrobe.addListener(_showNotice);
    }
  }

  @override
  void dispose() {
    widget.wardrobe.removeListener(_showNotice);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.styles,
      builder: (context, _) => Scaffold(
        body: Column(
          children: [
            _header(context),
            Expanded(
              child: IndexedStack(
                index: _tab.index,
                children: [
                  WardrobeScreen(
                    style: widget.styles.style,
                    wardrobe: widget.wardrobe,
                    scrollController: _scroll,
                    onOpenGarment: _openGarment,
                    onStyle: () => showStyleSheet(context, widget.styles),
                  ),
                  StylesScreen(controller: widget.styles),
                  SettingsScreen(wardrobe: widget.wardrobe),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SofiaNavBar(current: _tab, onSelect: (tab) => setState(() => _tab = tab)),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final style = widget.styles.style;
    final wardrobeTab = _tab == SofiaTab.wardrobe;
    return SofiaHeader(
      style: style,
      title: switch (_tab) {
        SofiaTab.wardrobe => Textos.wardrobeTitle,
        SofiaTab.styles => Textos.tabStyles,
        SofiaTab.settings => Textos.tabSettings,
      },
      wardrobeTooltip: wardrobeTab ? Textos.backToTop : Textos.goWardrobe,
      onWardrobe: _goWardrobe,
      actions: [
        // En Bloom la pastilla va dentro del contenido, debajo de la cabecera.
        if (wardrobeTab && style != WardrobeStyle.bloom) ...[
          StylePill(style: style, onTap: () => showStyleSheet(context, widget.styles)),
          const SizedBox(width: 4),
        ],
        if (wardrobeTab) SearchButton(onTap: () => _search(context)),
      ],
    );
  }

  /// El botón del armario vuelve a esa solapa; si ya se está ahí, vuelve al
  /// comienzo de la lista.
  void _goWardrobe() {
    if (_tab != SofiaTab.wardrobe) {
      setState(() => _tab = SofiaTab.wardrobe);
    } else if (_scroll.hasClients) {
      _scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  void _openGarment(Garment garment) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GarmentViewerScreen(wardrobe: widget.wardrobe, garmentId: garment.id),
      ),
    );
  }

  void _search(BuildContext context) {
    showSearch(context: context, delegate: GarmentSearch(widget.wardrobe, _openGarment));
  }

  void _showNotice() {
    final notice = widget.wardrobe.notice;
    if (notice == null) return;
    widget.wardrobe.clearNotice();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(notice)));
  }
}
