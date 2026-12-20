import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../state/wardrobe_controller.dart';
import '../../theme/sofia_theme.dart';
import '../widgets/confirm.dart';
import '../widgets/sofia_card.dart';

/// La solapa «Ajustes»: cuánto ocupa el armario en el teléfono, qué pasa con
/// los datos y cómo borrar todo.
///
/// Los diseños traen aquí una solapa «Perfil»; sin servidor no hay cuenta que
/// mostrar, así que el lugar lo ocupan los ajustes reales de la app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.wardrobe});

  final WardrobeController wardrobe;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    return ListenableBuilder(
      listenable: wardrobe,
      builder: (context, _) {
        final garments = wardrobe.garments;
        final draft = wardrobe.draft;
        final empty = garments.isEmpty && draft.isEmpty;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _SectionTitle(Textos.storageTitle),
            const SizedBox(height: 8),
            SofiaCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingRow(
                    label: Textos.storedGarments,
                    value: Textos.garments(garments.length),
                    icon: Icons.checkroom_outlined,
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _SettingRow(
                    label: Textos.photoSpace,
                    value: Textos.bytes(wardrobe.photoBytes),
                    icon: Icons.photo_library_outlined,
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  _SettingRow(
                    label: Textos.draftRow,
                    value: draft.isEmpty
                        ? Textos.noDraft
                        : Textos.draftPhotos(draft.photoCount, GarmentSide.values.length),
                    icon: Icons.hourglass_top,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _SectionTitle(Textos.privacyTitle),
            const SizedBox(height: 8),
            Text(
              Textos.privacyBody,
              style: text.bodyMedium!.copyWith(color: palette[PaletteRole.muted]),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: empty || wardrobe.busy ? null : () => _deleteAll(context, garments.length),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(color: Theme.of(context).colorScheme.error),
              ),
              icon: const Icon(Icons.delete_outline, size: 18),
              label: Text(Textos.deleteAllGarments),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAll(BuildContext context, int count) async {
    final confirmed = await confirm(
      context,
      title: Textos.confirmDeleteAllTitle,
      body: Textos.confirmDeleteAll(count),
      confirmLabel: Textos.deleteAll,
    );
    if (confirmed) await wardrobe.deleteAll();
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: context.sofiaText.headlineSmallSans.copyWith(color: palette[PaletteRole.onBackground]),
      ),
    );
  }
}

/// Una fila «concepto · valor» de la tarjeta de almacenamiento.
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: ListTile(
        leading: Icon(icon, color: palette[PaletteRole.accent]),
        title: Text(label, style: text.bodyMedium!.copyWith(color: palette[PaletteRole.onCard])),
        trailing: Text(
          value,
          style: text.labelLarge!.copyWith(color: palette[PaletteRole.onCard]),
        ),
      ),
    );
  }
}
