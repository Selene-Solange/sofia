import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../domain/wardrobe_style.dart';
import '../../l10n/textos.dart';
import '../../state/wardrobe_controller.dart';
import '../../theme/sofia_theme.dart';
import '../widgets/capture_panel.dart';
import '../widgets/draft_card.dart';
import '../widgets/empty_wardrobe.dart';
import '../widgets/garment_card.dart';
import '../widgets/confirm.dart';
import '../widgets/save_garment_sheet.dart';
import '../widgets/sofia_header.dart';

/// La pantalla del armario. Cada estilo la compone distinto, siguiendo su
/// diseño de Stitch:
///
/// | Estilo | Composición |
/// | --- | --- |
/// | Elegance | Panel de captura, borrador y grilla editorial de dos columnas. |
/// | Noir | Carrusel horizontal de prendas y después panel y borrador. |
/// | Bloom | Título «Sofía» con la pastilla de estilo, panel y grilla «Prendas recientes». |
/// | Muse | Saludo «Tu colección», panel y collage asimétrico «Explorar prendas». |
/// | Natural | Panel y grilla «Tu selección». |
class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({
    super.key,
    required this.style,
    required this.wardrobe,
    required this.scrollController,
    required this.onOpenGarment,
    required this.onStyle,
  });

  final WardrobeStyle style;
  final WardrobeController wardrobe;
  final ScrollController scrollController;

  /// Abre una prenda en el visor.
  final ValueChanged<Garment> onOpenGarment;

  /// Abre el selector de estilos.
  final VoidCallback onStyle;

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  PageController? _carousel;
  double? _carouselFraction;

  @override
  void dispose() {
    _carousel?.dispose();
    super.dispose();
  }

  /// El controlador del carrusel, nuevo cuando cambia el ancho de las tarjetas.
  PageController _carouselFor(double fraction) {
    final current = _carousel;
    if (current != null && _carouselFraction == fraction) return current;
    // El controlador anterior todavía puede estar unido a la vista que se va.
    WidgetsBinding.instance.addPostFrameCallback((_) => current?.dispose());
    _carouselFraction = fraction;
    return _carousel = PageController(viewportFraction: fraction);
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final wardrobe = widget.wardrobe;
    final garments = wardrobe.garments;
    final draft = wardrobe.draft;
    final busy = wardrobe.busy;

    final capture = CapturePanel(
      style: style,
      side: wardrobe.side,
      draft: draft,
      busy: busy,
      onSide: wardrobe.selectSide,
      onCapture: wardrobe.capture,
    );
    final draftCard = draft.isEmpty
        ? null
        : DraftCard(
            style: style,
            draft: draft,
            side: wardrobe.side,
            photoOf: wardrobe.store.draftPhoto,
            busy: busy,
            onPickSide: wardrobe.selectSide,
            onComplete: wardrobe.completeDraft,
            onSave: () => _saveGarment(context),
            onDiscard: () => _discardDraft(context),
          );
    final empty = EmptyWardrobe(busy: busy, onCapture: wardrobe.capture);

    final slivers = <Widget>[
      ...switch (style) {
        WardrobeStyle.noir => [
            if (garments.isNotEmpty) ...[
              _titleSliver(style, garments.length),
              _carouselSliver(garments),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
            _listSliver([
              capture,
              if (draftCard != null) ..._gap(draftCard),
              if (garments.isEmpty) ..._gap(empty),
            ], top: 8),
          ],
        WardrobeStyle.bloom => [
            _listSliver([_bloomTitleRow(context, style, widget.onStyle), ..._gap(capture), if (draftCard != null) ..._gap(draftCard)], bottom: garments.isEmpty ? 0.0 : 16.0),
            if (garments.isEmpty) _listSliver([empty], top: 0) else ..._garmentSlivers(style, garments),
          ],
        WardrobeStyle.muse => [
            _listSliver([_museGreeting(context, garments.length), ..._gap(capture), if (draftCard != null) ..._gap(draftCard)], bottom: garments.isEmpty ? 0.0 : 24.0),
            if (garments.isEmpty) _listSliver([empty], top: 0) else ..._garmentSlivers(style, garments),
          ],
        _ => [
            _listSliver([capture, if (draftCard != null) ..._gap(draftCard)], bottom: garments.isEmpty ? 0.0 : 24.0),
            if (garments.isEmpty) _listSliver([empty], top: 0) else ..._garmentSlivers(style, garments),
          ],
      },
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];

    return ListenableBuilder(
      listenable: wardrobe,
      builder: (context, _) => CustomScrollView(controller: widget.scrollController, slivers: slivers),
    );
  }

  Future<void> _saveGarment(BuildContext context) => showSaveGarmentSheet(context, widget.wardrobe);

  Future<void> _discardDraft(BuildContext context) async {
    final confirmed = await confirm(
      context,
      title: Textos.confirmDiscardTitle,
      body: Textos.confirmDiscardBody,
      confirmLabel: Textos.discard,
    );
    if (confirmed) await widget.wardrobe.discardDraft();
  }

  /// El título de la sección de prendas con la cantidad a la derecha.
  Widget _titleSliver(WardrobeStyle style, int count) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      sliver: SliverToBoxAdapter(child: SectionTitle(style: style, count: count)),
    );
  }

  Widget _listSliver(List<Widget> children, {double top = 8, double bottom = 0}) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20, top, 20, bottom),
      sliver: SliverList.list(children: children),
    );
  }

  Widget _carouselSliver(List<Garment> garments) {
    return SliverToBoxAdapter(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth * 0.84).clamp(220.0, 340.0);
          final imageHeight = (cardWidth - 12) * 5 / 4;
          final scale = MediaQuery.textScalerOf(context).scale(1);
          return SizedBox(
            height: imageHeight + 16 + 24 * scale + 2 + 16 * scale + 16 + 2,
            child: PageView.builder(
              controller: _carouselFor(cardWidth / constraints.maxWidth),
              padEnds: false,
              itemCount: garments.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GarmentCard(
                  garment: garments[index],
                  front: widget.wardrobe.store.garmentPhoto(garments[index], GarmentSide.front),
                  variant: GarmentCardVariant.carousel,
                  cacheWidth: (cardWidth * MediaQuery.devicePixelRatioOf(context)).round(),
                  onOpen: () => widget.onOpenGarment(garments[index]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// La sección de prendas de los estilos con grilla o collage.
  List<Widget> _garmentSlivers(WardrobeStyle style, List<Garment> garments) {
    if (style == WardrobeStyle.muse) {
      return [
        _titleSliver(style, garments.length),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(child: _Collage(garments: garments, wardrobe: widget.wardrobe, onOpen: widget.onOpenGarment)),
        ),
      ];
    }
    return [
      _titleSliver(style, garments.length),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - SofiaTheme.gutter) / 2;
            return SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: SofiaTheme.gutter,
                crossAxisSpacing: SofiaTheme.gutter,
                mainAxisExtent: _gridCardHeight(context, style, cardWidth),
              ),
              itemCount: garments.length,
              itemBuilder: (context, index) {
                final garment = garments[index];
                return GarmentCard(
                  garment: garment,
                  front: widget.wardrobe.store.garmentPhoto(garment, GarmentSide.front),
                  variant: style == WardrobeStyle.elegance ? GarmentCardVariant.editorial : GarmentCardVariant.cover,
                  shadow: style == WardrobeStyle.bloom,
                  cacheWidth: (cardWidth * MediaQuery.devicePixelRatioOf(context)).round(),
                  onOpen: () => widget.onOpenGarment(garment),
                );
              },
            );
          },
        ),
      ),
    ];
  }

  /// Alto de una tarjeta de la grilla: la foto más el nombre y la fecha.
  static double _gridCardHeight(BuildContext context, WardrobeStyle style, double cardWidth) {
    final inner = cardWidth - 16;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final photo = style == WardrobeStyle.elegance ? (inner - 24) * 4 / 3 : inner * 5 / 4;
    final name = style == WardrobeStyle.elegance ? 20 : 16;
    return 8 + photo + 8 + name * scale + 16 * scale + 8;
  }

  /// En Bloom el título «Sofía» y la pastilla de estilo van dentro del
  /// contenido, debajo de la cabecera compacta.
  static Widget _bloomTitleRow(BuildContext context, WardrobeStyle style, VoidCallback onStyle) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            Textos.appTitle,
            style: context.sofiaText.display.copyWith(color: palette[PaletteRole.onBackground]),
          ),
        ),
        const SizedBox(width: 8),
        StylePill(style: style, onTap: onStyle),
      ],
    );
  }

  /// En Muse el saludo trae la cantidad de prendas y de dónde son.
  static Widget _museGreeting(BuildContext context, int count) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Textos.museGreeting,
            style: context.sofiaText.display.copyWith(color: palette[PaletteRole.onBackground]),
          ),
          const SizedBox(height: 2),
          Text(
            '${Textos.garments(count)} · ${Textos.onlyInThisPhone}',
            style: context.sofiaText.bodySmall!.copyWith(color: palette[PaletteRole.muted]),
          ),
        ],
      ),
    );
  }
}

/// Separa un widget del anterior.
List<Widget> _gap(Widget child) => [const SizedBox(height: 16), child];

/// El título de la sección de prendas con su cantidad.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.style, required this.count});

  final WardrobeStyle style;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final title = Text(
      Textos.garmentsTitle(style),
      style: switch (style) {
        WardrobeStyle.elegance => text.headlineLargeSerif,
        WardrobeStyle.natural => text.display,
        WardrobeStyle.noir => text.headlineMediumSerif,
        _ => text.headlineSmallSans,
      }.copyWith(color: palette[PaletteRole.onBackground]),
    );
    final countLabel = Text(
      Textos.garments(count),
      style: text.labelMedium!.copyWith(color: palette[PaletteRole.muted]),
    );
    if (style == WardrobeStyle.elegance) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Textos.garmentsEyebrow,
                  style: text.labelSmall!.copyWith(color: palette[PaletteRole.muted], letterSpacing: 0.44),
                ),
                const SizedBox(height: 2),
                title,
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(padding: const EdgeInsets.only(bottom: 4), child: countLabel),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        const SizedBox(width: 8),
        countLabel,
      ],
    );
  }
}

/// El collage asimétrico de Muse: dos columnas de fichas con fotos de distinta
/// proporción, y la segunda empieza más abajo.
class _Collage extends StatelessWidget {
  const _Collage({required this.garments, required this.wardrobe, required this.onOpen});

  final List<Garment> garments;
  final WardrobeController wardrobe;
  final ValueChanged<Garment> onOpen;

  /// Alto de la foto dividido por el ancho, según la columna y la posición.
  static const _leftAspects = [0.75, 1.0];
  static const _rightAspects = [0.8, 1.0, 0.75];

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    Widget column(List<Garment> items, List<double> aspects, {bool offset = false}) {
      return Expanded(
        child: Padding(
          padding: EdgeInsets.only(top: offset ? 16 : 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: SofiaTheme.gutter),
                LayoutBuilder(
                  builder: (context, constraints) => GarmentCard(
                    garment: items[i],
                    front: wardrobe.store.garmentPhoto(items[i], GarmentSide.front),
                    variant: GarmentCardVariant.collage,
                    aspect: aspects[i % aspects.length],
                    cacheWidth: (constraints.maxWidth * dpr).round(),
                    onOpen: () => onOpen(items[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final left = <Garment>[], right = <Garment>[];
    for (var i = 0; i < garments.length; i++) {
      (i.isEven ? left : right).add(garments[i]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        column(left, _leftAspects),
        const SizedBox(width: SofiaTheme.gutter),
        column(right, _rightAspects, offset: true),
      ],
    );
  }
}
