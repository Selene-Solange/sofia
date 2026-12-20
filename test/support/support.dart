import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter/widgets.dart';
import 'package:sofia/data/photo_picker.dart';
import 'package:sofia/data/wardrobe_store.dart';
import 'package:sofia/domain/garment.dart';

export 'package:sofia/data/photo_picker.dart';
export 'package:sofia/data/style_store.dart';
export 'package:sofia/data/wardrobe_store.dart';
export 'package:sofia/domain/garment.dart';
export 'package:sofia/domain/wardrobe_style.dart';
export 'package:sofia/state/style_controller.dart';
export 'package:sofia/state/wardrobe_controller.dart';

/// Una foto válida de 1×1 píxel: decodifica sin errores en las pruebas.
const List<int> kPhotoBytes = [
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, 0x49, 0x48, 0x44, 0x52, //
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x04, 0x00, 0x00, 0x00, 0xb5, 0x1c, 0x0c,
  0x02, 0x00, 0x00, 0x00, 0x0b, 0x49, 0x44, 0x41, 0x54, 0x78, 0xda, 0x63, 0x64, 0x60, 0x00, 0x00,
  0x00, 0x06, 0x00, 0x02, 0x30, 0x81, 0xd0, 0x2f, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4e, 0x44,
  0xae, 0x42, 0x60, 0x82,
];

/// Una carpeta temporaria que se borra al terminar la prueba.
Directory temporaryDirectory() {
  final directory = Directory.systemTemp.createTempSync('sofia_test_');
  addTearDown(() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });
  return directory;
}

/// Escribe una foto en [directory] y la devuelve.
File writePhoto(Directory directory, String name, [List<int> bytes = kPhotoBytes]) {
  final file = File('${directory.path}/$name')..createSync(recursive: true);
  return file..writeAsBytesSync(bytes, flush: true);
}

/// Un almacén de armario sobre una carpeta temporaria.
WardrobeStore temporaryStore() => WardrobeStore(temporaryDirectory());

/// La cámara y la galería de las pruebas: devuelven lo que se les indica y
/// recuerdan qué se les pidió.
class FakePhotoPicker implements PhotoPicker {
  @override
  bool canRecoverLostPhoto = false;

  /// Lo que entrega `recoverLostPhoto`.
  RecoveredPhoto? recovered;

  /// Si consultar al sistema por una foto perdida falla.
  bool recoveryFails = false;

  /// Lo que entrega `pick`.
  String? nextPick;

  /// Si `pick` falla con este error.
  Object? pickError;

  /// Los orígenes que se pidieron, en orden.
  final picks = <PhotoOrigin>[];

  int recoverCalls = 0;

  @override
  Future<RecoveredPhoto?> recoverLostPhoto() async {
    recoverCalls++;
    if (recoveryFails) throw StateError('el sistema no respondió');
    return recovered;
  }

  @override
  Future<String?> pick(PhotoOrigin origin) async {
    picks.add(origin);
    if (pickError != null) throw pickError!;
    return nextPick;
  }
}

/// Deja en el almacén prendas guardadas con esos nombres (tal cual: `null` es
/// sin nombre), cada una con sus dos fotos.
Future<List<Garment>> seedGarments(WardrobeStore store, List<String?> names) async {
  await store.init();
  final garments = <Garment>[];
  for (final name in names) {
    await store.discardDraft();
    final photos = temporaryDirectory();
    for (final side in GarmentSide.values) {
      await store.importPhoto(writePhoto(photos, side.fileName).path, side);
    }
    garments.add(await store.saveDraft(name: name));
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
  await store.discardDraft();
  return garments;
}

/// Corre una acción con entrada y salida reales dentro de una prueba de
/// widgets y espera a que la interfaz se acomode.
Future<void> runAndSettle(WidgetTester tester, Future<void> Function() action) async {
  await tester.runAsync(() async {
    await action();
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();
}

/// Da el tamaño de un teléfono a la prueba.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Desarma la app y deja pasar los avisos (los mensajes flotantes tienen
/// temporizadores que la prueba no puede dejar pendientes).
Future<void> tearDownApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 10));
}
