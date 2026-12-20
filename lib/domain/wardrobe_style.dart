/// Los cinco estilos visuales del armario, en el orden en que se eligen.
///
/// El identificador es lo que se guarda en el disco; el rótulo es el nombre que
/// ve la persona y coincide con el del diseño de Stitch.
enum WardrobeStyle {
  elegance('elegance', 'Elegance'),
  noir('noir', 'Noir'),
  bloom('bloom', 'Bloom'),
  muse('muse', 'Muse'),
  natural('natural', 'Natural');

  const WardrobeStyle(this.id, this.label);

  /// Nombre guardado en el disco y usado para probar.
  final String id;

  /// Nombre que se muestra en la interfaz.
  final String label;

  /// El estilo que se usa cuando todavía no hay una elección guardada.
  static const defaultStyle = elegance;

  /// El estilo con ese identificador, o `null` si no existe.
  static WardrobeStyle? byId(String id) {
    for (final style in values) {
      if (style.id.toLowerCase() == id.trim().toLowerCase()) return style;
    }
    return null;
  }

  /// El estilo con ese identificador o, si no existe o no se puede leer, el
  /// estilo por defecto.
  static WardrobeStyle parse(String id) => byId(id) ?? defaultStyle;
}
