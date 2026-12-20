import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../state/wardrobe_controller.dart';
import '../../theme/sofia_theme.dart';
import '../widgets/garment_photo.dart';

/// La búsqueda del armario: filtra las prendas por su nombre mientras se
/// escribe. Las prendas sin nombre no se pueden encontrar por texto; la
/// búsqueda lo dice en vez de devolver una lista vacía sin explicación.
class GarmentSearch extends SearchDelegate<void> {
  GarmentSearch(this.wardrobe, this.onOpen);

  final WardrobeController wardrobe;

  /// Abre una prenda en el visor.
  final ValueChanged<Garment> onOpen;

  @override
  String get searchFieldLabel => Textos.searchHint;

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            tooltip: Textos.clearSearch,
            icon: const Icon(Icons.close),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        tooltip: Textos.goBack,
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final palette = context.palette;
    final garments = wardrobe.garments;
    if (garments.isEmpty) return _Message(Textos.searchNoGarments);
    final text = query.trim().toLowerCase();
    final named = garments.where((garment) => garment.name != null);
    if (named.isEmpty) return _Message(Textos.searchNoNames);
    final matches = text.isEmpty
        ? named.toList()
        : named.where((garment) => garment.name!.toLowerCase().contains(text)).toList();
    if (matches.isEmpty) return _Message(Textos.searchFailed(query.trim()));

    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: matches.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              Textos.searchResults(matches.length),
              style: context.sofiaText.labelMedium!.copyWith(color: palette[PaletteRole.muted]),
            ),
          );
        }
        final garment = matches[index - 1];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          leading: SizedBox(
            width: 48,
            height: 60,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette[PaletteRole.well],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: GarmentPhoto(
                  file: wardrobe.store.garmentPhoto(garment, GarmentSide.front),
                  fit: BoxFit.contain,
                  cacheWidth: (40 * dpr).round(),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          title: Text(garment.displayName),
          subtitle: Text(
            Textos.savedOn(garment.createdAt),
            style: context.sofiaText.bodySmall!.copyWith(color: palette[PaletteRole.muted]),
          ),
          onTap: () => onOpen(garment),
        );
      },
    );
  }
}

/// Un mensaje centrado para cuando no hay resultados que mostrar.
class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: context.sofiaText.bodyLarge!.copyWith(color: palette[PaletteRole.muted]),
        ),
      ),
    );
  }
}
