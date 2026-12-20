import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';
import 'sofia_card.dart';

/// Lo que se ve cuando todavía no hay prendas: explica el primer paso y lo
/// ofrece como botón.
class EmptyWardrobe extends StatelessWidget {
  const EmptyWardrobe({super.key, required this.busy, required this.onCapture});

  final bool busy;

  /// Abre la cámara para la primera foto.
  final ValueChanged<PhotoOrigin> onCapture;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    return SofiaCard(
      busy: busy,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      child: Column(
        children: [
          Icon(Icons.checkroom_outlined, size: 44, color: palette[PaletteRole.accent]),
          const SizedBox(height: 16),
          Text(
            Textos.emptyTitle,
            textAlign: TextAlign.center,
            style: text.display.copyWith(color: palette[PaletteRole.onCard]),
          ),
          const SizedBox(height: 8),
          Text(
            Textos.emptyBody,
            textAlign: TextAlign.center,
            style: text.bodyMedium!.copyWith(color: palette[PaletteRole.cardMuted]),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: busy ? null : () => onCapture(PhotoOrigin.camera),
            icon: const Icon(Icons.photo_camera_outlined, size: 18),
            label: Text(Textos.emptyAction),
          ),
        ],
      ),
    );
  }
}
