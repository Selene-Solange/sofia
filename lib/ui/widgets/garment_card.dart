import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/garment.dart';
import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';
import 'garment_photo.dart';
import 'sofia_card.dart';

/// Cómo se presenta una prenda en el armario según el diseño:
/// - [GarmentCardVariant.editorial]: Elegance; la foto entra entera en la tarjeta.
/// - [GarmentCardVariant.cover]: Bloom y Natural; la foto recorta la tarjeta.
/// - [GarmentCardVariant.collage]: Muse; la foto entra entera, a distintas alturas.
/// - [GarmentCardVariant.carousel]: Noir; tarjeta ancha con pie de foto.
enum GarmentCardVariant { editorial, cover, collage, carousel }

/// Una prenda en el armario. Al tocarla se abre en el visor.
class GarmentCard extends StatelessWidget {
  const GarmentCard({
    super.key,
    required this.garment,
    required this.front,
    required this.variant,
    required this.cacheWidth,
    required this.onOpen,
    this.aspect = 0.8,
    this.shadow = false,
  });

  final Garment garment;

  /// Su foto frontal, la que identifica la prenda en el armario.
  final File front;

  final GarmentCardVariant variant;

  /// Ancho máximo de decodificación de la miniatura, en píxeles.
  final int cacheWidth;

  /// Alto de la foto dividido por el ancho (sólo para el collage).
  final double aspect;

  final VoidCallback onOpen;

  /// Si lleva la sombra suave de los diseños con tarjetas blancas (Bloom).
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.sofiaText;
    final contain = variant == GarmentCardVariant.editorial || variant == GarmentCardVariant.collage;
    final (ratio, innerPadding, nameStyle) = switch (variant) {
      GarmentCardVariant.editorial => (4 / 3, 12.0, text.bodyMedium!.copyWith(fontWeight: FontWeight.w500)),
      GarmentCardVariant.cover => (5 / 4, 0.0, text.labelMedium!),
      GarmentCardVariant.collage => (aspect, 8.0, text.labelLarge!),
      GarmentCardVariant.carousel => (5 / 4, 0.0, text.headlineSmallSans),
    };
    final photo = GarmentPhoto(
      file: front,
      fit: contain ? BoxFit.contain : BoxFit.cover,
      cacheWidth: cacheWidth,
      borderRadius: BorderRadius.circular(8),
      semanticsLabel: garment.displayName,
    );
    final date = Text(
      Textos.savedOn(garment.createdAt),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.bodySmall!.copyWith(color: palette[PaletteRole.garmentMuted]),
    );
    final name = Text(
      garment.displayName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: nameStyle.copyWith(
        color: garment.name == null ? palette[PaletteRole.garmentMuted] : palette[PaletteRole.onGarmentCard],
      ),
    );

    if (variant == GarmentCardVariant.carousel) {
      return _CarouselCard(photo: photo, name: name, date: date, onOpen: onOpen);
    }

    return SofiaCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(8),
      shadow: shadow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1 / ratio,
            child: Container(
              decoration: BoxDecoration(
                color: palette[PaletteRole.well],
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(innerPadding),
              child: photo,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [name, date],
            ),
          ),
        ],
      ),
    );
  }
}

/// La tarjeta ancha del carrusel de Noir.
class _CarouselCard extends StatelessWidget {
  const _CarouselCard({required this.photo, required this.name, required this.date, required this.onOpen});

  final Widget photo;
  final Widget name;
  final Widget date;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SofiaCard(
      onTap: onOpen,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(aspectRatio: 4 / 5, child: photo),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, const SizedBox(height: 2), date],
                ),
                ),
                Icon(Icons.arrow_forward, color: palette[PaletteRole.muted]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
