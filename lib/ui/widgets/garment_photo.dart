import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../l10n/textos.dart';
import '../../theme/sofia_theme.dart';

/// Una foto del armario.
///
/// La fecha y el tamaño del archivo entran en la clave de la caché de imágenes:
/// cuando el archivo cambia (el borrador reusa los mismos nombres), la foto se
/// vuelve a leer en lugar de mostrar la anterior.
class GarmentPhoto extends StatelessWidget {
  const GarmentPhoto({
    super.key,
    required this.file,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.borderRadius = BorderRadius.zero,
    this.semanticsLabel,
  });

  final File file;

  /// Cómo ocupa el espacio la foto.
  final BoxFit fit;

  /// Ancho máximo de decodificación en píxeles; las miniaturas no necesitan más.
  final int? cacheWidth;

  final BorderRadius borderRadius;

  /// Lo que lee un lector de pantalla; `null` para no anunciarla por separado.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: semanticsLabel,
      image: true,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Image(
          image: ResizeImage.resizeIfNeeded(
            cacheWidth,
            null,
            _VersionedFileImage(file, version: _versionOf(file)),
          ),
          fit: fit,
          errorBuilder: (context, error, stackTrace) => UnreadablePhoto(color: palette[PaletteRole.muted]),
        ),
      ),
    );
  }

  static int _versionOf(File file) {
    try {
      final stat = file.statSync();
      return Object.hash(stat.modified.microsecondsSinceEpoch, stat.size);
    } on FileSystemException {
      return 0;
    }
  }
}

class _VersionedFileImage extends FileImage {
  const _VersionedFileImage(super.file, {required this.version});

  final int version;

  @override
  bool operator ==(Object other) =>
      other is _VersionedFileImage && other.file == file && other.version == version;

  @override
  int get hashCode => Object.hash(file, version);
}

/// Lo que se ve cuando una foto no se puede leer.
class UnreadablePhoto extends StatelessWidget {
  const UnreadablePhoto({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Textos.photoUnreadable,
      image: true,
      child: ExcludeSemantics(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_outlined, color: color, size: 28),
                const SizedBox(height: 6),
                Text(
                  Textos.photoUnreadable,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(color: color, height: 1.2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
