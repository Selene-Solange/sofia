import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';
import '../../state/wardrobe_controller.dart';
import '../widgets/confirm.dart';
import '../widgets/garment_photo.dart';

enum _ViewerAction { rename, delete }

/// El visor: una prenda a pantalla completa, con sus dos lados. Se pasa de un
/// lado al otro deslizando, se puede hacer zoom y se puede cambiar el nombre o
/// borrar la prenda.
class GarmentViewerScreen extends StatefulWidget {
  const GarmentViewerScreen({super.key, required this.wardrobe, required this.garmentId});

  final WardrobeController wardrobe;

  /// La prenda que se abre; se vuelve a buscar por si cambió mientras estaba
  /// abierta.
  final String garmentId;

  @override
  State<GarmentViewerScreen> createState() => _GarmentViewerScreenState();
}

class _GarmentViewerScreenState extends State<GarmentViewerScreen> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: widget.wardrobe,
        builder: (context, _) {
          final garment = _findGarment();
          if (garment == null) {
            // La prenda ya no está (se borró desde otra pantalla): se cierra.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) Navigator.pop(context);
            });
            return const SizedBox.shrink();
          }
          final side = GarmentSide.values[_index];
          return Stack(
            children: [
              PageView.builder(
                controller: _pages,
                itemCount: GarmentSide.values.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) {
                  final pageSide = GarmentSide.values[index];
                  return InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: Center(
                      child: GarmentPhoto(
                        file: widget.wardrobe.store.garmentPhoto(garment, pageSide),
                        fit: BoxFit.contain,
                        semanticsLabel: '${garment.displayName}, ${pageSide.label}',
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: Textos.goBack,
                        color: Colors.white,
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Text(
                          garment.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.sofiaText.titleLarge!.copyWith(color: Colors.white),
                        ),
                      ),
                      PopupMenuButton<_ViewerAction>(
                        tooltip: Textos.viewerMore,
                        iconColor: Colors.white,
                        onSelected: (action) => _onAction(context, garment, action),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: _ViewerAction.rename,
                            child: ListTile(leading: Icon(Icons.edit_outlined), title: Text(Textos.viewerRename)),
                          ),
                          PopupMenuItem(
                            value: _ViewerAction.delete,
                            child: ListTile(
                              leading: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                              title: Text(Textos.viewerDelete),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: Row(
                      children: [
                        _SideLabel(side.label),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${Textos.savedOn(garment.createdAt)} · ${Textos.viewerHint}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.sofiaText.bodySmall!.copyWith(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Garment? _findGarment() {
    for (final garment in widget.wardrobe.garments) {
      if (garment.id == widget.garmentId) return garment;
    }
    return null;
  }

  Future<void> _onAction(BuildContext context, Garment garment, _ViewerAction action) async {
    switch (action) {
      case _ViewerAction.rename:
        final name = await askText(
          context,
          title: Textos.renameTitle,
          label: Textos.garmentName,
          hint: Textos.nameHint,
          confirmLabel: Textos.save,
          initial: garment.name ?? '',
        );
        if (name != null) await widget.wardrobe.renameGarment(garment, name);
      case _ViewerAction.delete:
        final confirmed = await confirm(
          context,
          title: Textos.confirmDeleteTitle,
          body: Textos.confirmDeleteBody,
          confirmLabel: Textos.delete,
        );
        if (confirmed) {
          final deleted = await widget.wardrobe.deleteGarment(garment);
          if (deleted && context.mounted) Navigator.pop(context);
        }
    }
  }
}

/// El rótulo del lado que se está viendo («Frontal» o «Trasera»).
class _SideLabel extends StatelessWidget {
  const _SideLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(140),
          border: Border.all(color: Colors.white24),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: context.sofiaText.labelMedium!.copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
