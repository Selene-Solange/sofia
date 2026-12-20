import 'package:material_ui/material_ui.dart';

import '../../l10n/textos.dart';
import '../../state/style_controller.dart';
import '../../theme/sofia_theme.dart';
import '../widgets/sofia_card.dart';
import 'style_options.dart';

/// La solapa «Estilos»: elige cómo se ve el armario.
class StylesScreen extends StatelessWidget {
  const StylesScreen({super.key, required this.controller});

  final StyleController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          Textos.stylesIntro,
          style: text.bodyMedium!.copyWith(color: palette[PaletteRole.muted]),
        ),
        const SizedBox(height: 20),
        StyleOptions(controller: controller),
        const SizedBox(height: 12),
        SofiaCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Textos.aboutStylesTitle,
                style: text.titleMedium!.copyWith(color: palette[PaletteRole.onCard]),
              ),
              const SizedBox(height: 4),
              Text(
                Textos.aboutStylesBody,
                style: text.bodySmall!.copyWith(color: palette[PaletteRole.cardMuted]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// La hoja que abre la pastilla de la cabecera para cambiar de estilo sin
/// salir del armario.
Future<void> showStyleSheet(BuildContext context, StyleController controller) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Textos.changeStyle,
            style: context.sofiaText.headlineMediumSerif.copyWith(color: context.palette[PaletteRole.onBackground]),
          ),
          const SizedBox(height: 16),
          StyleOptions(controller: controller),
        ],
      ),
    ),
  );
}
