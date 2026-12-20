import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../state/wardrobe_controller.dart';
import '../../theme/sofia_theme.dart';
import 'garment_photo.dart';

/// Pide el nombre (opcional) de la prenda y guarda el borrador. Devuelve si se
/// guardó.
Future<bool> showSaveGarmentSheet(BuildContext context, WardrobeController wardrobe) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _SaveGarmentSheet(wardrobe: wardrobe),
  );
  return saved ?? false;
}

class _SaveGarmentSheet extends StatefulWidget {
  const _SaveGarmentSheet({required this.wardrobe});

  final WardrobeController wardrobe;

  @override
  State<_SaveGarmentSheet> createState() => _SaveGarmentSheetState();
}

class _SaveGarmentSheetState extends State<_SaveGarmentSheet> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final garment = await widget.wardrobe.saveDraft(_name.text);
    if (garment != null && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final draft = widget.wardrobe.draft;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Textos.saveTitle,
              style: text.headlineMediumSerif.copyWith(color: palette[PaletteRole.onBackground]),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final side in GarmentSide.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SizedBox(
                      width: 72,
                      height: 90,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette[PaletteRole.well],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: GarmentPhoto(
                            file: widget.wardrobe.store.draftPhoto(side),
                            fit: BoxFit.contain,
                            borderRadius: BorderRadius.circular(4),
                            semanticsLabel: side.label,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: Textos.nameOptional, hintText: Textos.nameHint),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(Textos.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: widget.wardrobe.busy || !draft.isComplete ? null : _save,
                    icon: const Icon(Icons.check, size: 18),
                    label: Text(Textos.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
