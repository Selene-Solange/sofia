import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../domain/wardrobe_style.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';
import 'garment_photo.dart';
import 'sofia_card.dart';

/// La prenda que se está cargando pero todavía no se guardó. Dice qué foto falta
/// y permite completarla, guardarla o descartarla.
///
/// En los diseños este lugar lo ocupa una tarjeta de «Procesando…», que
/// supondría un servidor; acá muestra el estado real del borrador.
class DraftCard extends StatelessWidget {
  const DraftCard({
    super.key,
    required this.style,
    required this.draft,
    required this.side,
    required this.photoOf,
    required this.busy,
    required this.onPickSide,
    required this.onComplete,
    required this.onSave,
    required this.onDiscard,
  });

  final WardrobeStyle style;
  final Draft draft;
  final GarmentSide side;

  /// La foto de cada lado del borrador.
  final File Function(GarmentSide side) photoOf;
  final bool busy;

  /// Elige el lado de una foto para repetirla.
  final ValueChanged<GarmentSide> onPickSide;

  /// Abre la cámara para el lado que falta.
  final VoidCallback onComplete;

  /// Guarda el borrador como prenda.
  final VoidCallback onSave;

  /// Pide confirmación y borra el borrador.
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final complete = draft.isComplete;
    final titleStyle = switch (style) {
      WardrobeStyle.elegance => text.headlineMediumSerif,
      WardrobeStyle.noir => text.headlineSmallSans,
      _ => text.labelLarge!,
    };
    final (width, height) = switch (style) {
      WardrobeStyle.elegance => (96.0, 112.0),
      WardrobeStyle.noir => (56.0, 56.0),
      WardrobeStyle.bloom => (48.0, 48.0),
      _ => (64.0, 64.0),
    };

    return SofiaCard(
      busy: busy,
      padding: const EdgeInsets.all(12),
      shadow: style == WardrobeStyle.bloom || style == WardrobeStyle.muse,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (final candidate in GarmentSide.values)
                if (draft.has(candidate)) ...[
                  _DraftThumb(
                    side: candidate,
                    file: photoOf(candidate),
                    width: width,
                    height: height,
                    selected: candidate == side,
                    contain: style == WardrobeStyle.elegance || style == WardrobeStyle.muse,
                    onTap: busy ? null : () => onPickSide(candidate),
                  ),
                  const SizedBox(width: 8),
                ],
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      complete ? Textos.draftReadyTitle : Textos.draftIncompleteTitle,
                      style: titleStyle.copyWith(color: palette[PaletteRole.onCard]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      complete ? Textos.draftReadyBody : Textos.missingPhoto(draft.missingSide!.label),
                      style: text.bodySmall!.copyWith(color: palette[PaletteRole.cardMuted]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _ProgressChip(label: Textos.draftPhotos(draft.photoCount, GarmentSide.values.length)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            Textos.draftRepeatHint,
            style: text.bodySmall!.copyWith(color: palette[PaletteRole.cardMuted]),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: busy ? null : (complete ? onSave : onComplete),
                icon: Icon(complete ? Icons.check : Icons.photo_camera_outlined, size: 18),
                label: Text(complete ? Textos.draftSave : Textos.draftCompleteAction),
              ),
              TextButton.icon(
                onPressed: busy ? null : onDiscard,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(Textos.draftDiscard),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Una foto del borrador. Tocarla elige ese lado para repetirla.
class _DraftThumb extends StatelessWidget {
  const _DraftThumb({
    required this.side,
    required this.file,
    required this.width,
    required this.height,
    required this.selected,
    required this.contain,
    required this.onTap,
  });

  final GarmentSide side;
  final File file;
  final double width;
  final double height;
  final bool selected;
  final bool contain;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const radius = BorderRadius.all(Radius.circular(8));
    return Semantics(
      button: true,
      selected: selected,
      label: '${side.label}. ${Textos.draftRepeatHint}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: palette[PaletteRole.well],
            borderRadius: radius,
            border: Border.all(
              color: selected ? palette[PaletteRole.accent] : Colors.transparent,
              width: 2,
            ),
          ),
          child: Padding(
            padding: contain ? const EdgeInsets.all(8) : EdgeInsets.zero,
            child: GarmentPhoto(
              file: file,
              fit: contain ? BoxFit.contain : BoxFit.cover,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
    );
  }
}

/// «1 de 2 fotos»: cuántas fotos del borrador ya están.
class _ProgressChip extends StatelessWidget {
  const _ProgressChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: palette[PaletteRole.accentSoft],
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.sofiaText.labelSmall!.copyWith(color: palette[PaletteRole.onAccentSoft]),
      ),
    );
  }
}
