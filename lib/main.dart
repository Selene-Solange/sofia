import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'data/photo_picker.dart';
import 'data/style_store.dart';
import 'data/wardrobe_store.dart';
import 'state/style_controller.dart';
import 'state/wardrobe_controller.dart';

/// El nombre del archivo con el estilo elegido.
const styleFileName = 'estilo';

/// La carpeta del armario dentro de los documentos de la app.
const wardrobeFolderName = 'armario';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final documents = await getApplicationDocumentsDirectory();
    final wardrobe = WardrobeController(
      store: WardrobeStore(Directory('${documents.path}/$wardrobeFolderName')),
      picker: PhonePhotoPicker(),
    );
    // Antes de la primera pantalla: lee el armario y recupera la foto que el
    // sistema haya guardado de una ejecución anterior.
    await wardrobe.load();
    runApp(
      SofiaApp(
        styles: StyleController(StyleStore(File('${documents.path}/$styleFileName'))),
        wardrobe: wardrobe,
      ),
    );
  } on IOException {
    runApp(const StorageUnavailableApp());
  }
}
