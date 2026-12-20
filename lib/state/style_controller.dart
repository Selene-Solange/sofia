import 'package:flutter/foundation.dart';

import '../data/style_store.dart';
import '../domain/wardrobe_style.dart';

/// El estilo elegido. Arranca con el estilo guardado en el disco (o el
/// predeterminado) y persiste cada cambio.
class StyleController extends ChangeNotifier {
  StyleController(StyleStore store)
      : _store = store,
        style = store.read() ?? WardrobeStyle.defaultStyle;

  final StyleStore _store;

  /// El estilo que se está usando.
  WardrobeStyle style;

  /// Cambia de estilo: lo aplica de inmediato y lo guarda en el disco.
  Future<void> select(WardrobeStyle next) async {
    if (next == style) return;
    style = next;
    notifyListeners();
    await _store.write(next);
  }
}
