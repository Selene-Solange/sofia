import 'dart:io';

import '../domain/wardrobe_style.dart';

/// Guarda el estilo elegido en un archivo de texto con su identificador.
///
/// La escritura es atómica: se escribe en un archivo temporario y se renombra,
/// así una interrupción no deja un estilo a medias.
class StyleStore {
  StyleStore(this.file);

  final File file;

  /// El estilo guardado, o `null` si todavía no hay ninguno o no se puede leer.
  WardrobeStyle? read() {
    try {
      if (!file.existsSync()) return null;
      return WardrobeStyle.byId(file.readAsStringSync());
    } on FileSystemException {
      return null;
    }
  }

  Future<void> write(WardrobeStyle style) async {
    await file.parent.create(recursive: true);
    final partial = File('${file.path}.tmp');
    await partial.writeAsString(style.id, flush: true);
    await partial.rename(file.path);
  }
}
