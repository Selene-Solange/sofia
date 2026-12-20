import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sofia/l10n/textos.dart';

import 'support/support.dart';

void main() {
  late WardrobeStore store;
  late Directory photos;

  setUp(() {
    store = temporaryStore();
    photos = temporaryDirectory();
  });

  test('arranca sin borrador ni prendas', () async {
    await store.init();
    expect(store.readDraft().isEmpty, isTrue);
    expect(store.listGarments(), isEmpty);
    expect(store.photoBytes(), 0);
  });

  group('borrador', () {
    test('guarda una foto en el lado que corresponde', () async {
      await store.importPhoto(writePhoto(photos, 'a').path, GarmentSide.back);
      final draft = store.readDraft();
      expect(draft.back, isTrue);
      expect(draft.front, isFalse);
      expect(store.draftPhoto(GarmentSide.back).lengthSync(), kPhotoBytes.length);
    });

    test('reemplaza la foto de un lado y no deja archivos temporarios', () async {
      await store.importPhoto(writePhoto(photos, 'a').path, GarmentSide.front);
      await store.importPhoto(writePhoto(photos, 'b').path, GarmentSide.front);
      expect(store.readDraft().photoCount, 1);
      expect(store.draftDir.listSync().map((e) => e.path.split('/').last), ['frente.jpg']);
    });

    test('rechaza una foto que no existe o que llegó vacía', () async {
      await expectLater(
        store.importPhoto('${photos.path}/no-esta', GarmentSide.front),
        throwsA(isA<WardrobeException>().having((e) => e.message, 'mensaje', Textos.photoMissing)),
      );
      final empty = File('${photos.path}/vacia')..createSync();
      await expectLater(
        store.importPhoto(empty.path, GarmentSide.front),
        throwsA(isA<WardrobeException>().having((e) => e.message, 'mensaje', Textos.photoEmpty)),
      );
      expect(store.readDraft().isEmpty, isTrue);
    });

    test('anota y quita el lado de una captura pendiente', () async {
      await store.markCapturePending(GarmentSide.back);
      expect(store.readDraft().pendingSide, GarmentSide.back);
      await store.clearCapturePending();
      expect(store.readDraft().pendingSide, isNull);
    });

    test('borra una foto o el borrador completo', () async {
      for (final side in GarmentSide.values) {
        await store.importPhoto(writePhoto(photos, side.fileName).path, side);
      }
      await store.markCapturePending(GarmentSide.front);
      await store.removeDraftPhoto(GarmentSide.front);
      expect(store.readDraft().front, isFalse);
      expect(store.readDraft().back, isTrue);
      expect(store.readDraft().pendingSide, isNull);

      await store.discardDraft();
      expect(store.readDraft().isEmpty, isTrue);
      expect(store.draftDir.listSync(), isEmpty);
    });
  });

  group('prendas', () {
    test('guarda el borrador como prenda con nombre opcional y vacía el borrador', () async {
      await store.importPhoto(writePhoto(photos, 'f').path, GarmentSide.front);
      await store.importPhoto(writePhoto(photos, 'b').path, GarmentSide.back);
      final garment = await store.saveDraft(name: '  Camisa de lino ');
      expect(garment.name, 'Camisa de lino');
      expect(store.garmentPhoto(garment, GarmentSide.front).existsSync(), isTrue);
      expect(store.garmentPhoto(garment, GarmentSide.back).existsSync(), isTrue);
      expect(store.readDraft().isEmpty, isTrue);
      expect(store.listGarments().single.id, garment.id);

      await store.importPhoto(writePhoto(photos, 'f2').path, GarmentSide.front);
      await store.importPhoto(writePhoto(photos, 'b2').path, GarmentSide.back);
      expect((await store.saveDraft(name: '')).name, isNull);
    });

    test('no guarda una prenda sin las dos fotos', () async {
      await store.importPhoto(writePhoto(photos, 'f').path, GarmentSide.front);
      await expectLater(
        store.saveDraft(),
        throwsA(isA<WardrobeException>().having((e) => e.message, 'mensaje', Textos.draftIncomplete)),
      );
      expect(store.listGarments(), isEmpty);
      expect(store.readDraft().front, isTrue);
    });

    test('queda guardada entre ejecuciones y se ordena de la más nueva a la más vieja', () async {
      final seeded = await seedGarments(store, ['Primera', 'Segunda', 'Tercera']);
      // Otro almacén sobre la misma carpeta: lo que ve la app al volver a abrirse.
      final reopened = WardrobeStore(store.root);
      expect(reopened.listGarments().map((garment) => garment.name), ['Tercera', 'Segunda', 'Primera']);
      expect(reopened.garmentPhoto(seeded.first, GarmentSide.back).existsSync(), isTrue);
    });

    test('cambia el nombre y lo puede quitar', () async {
      final garment = (await seedGarments(store, [null])).single;
      final renamed = await store.renameGarment(garment, ' Saco azul ');
      expect(renamed.name, 'Saco azul');
      expect(store.listGarments().single.name, 'Saco azul');
      expect((await store.renameGarment(renamed, '')).name, isNull);
      expect(store.listGarments().single.name, isNull);
    });

    test('borra una prenda con sus fotos', () async {
      final garment = (await seedGarments(store, ['Camisa'])).single;
      await store.deleteGarment(garment);
      expect(store.listGarments(), isEmpty);
      expect(store.garmentDir(garment).existsSync(), isFalse);
    });

    test('borra todo: prendas y borrador', () async {
      await seedGarments(store, ['Camisa', 'Saco']);
      await store.importPhoto(writePhoto(photos, 'f').path, GarmentSide.front);
      await store.deleteAll();
      expect(store.listGarments(), isEmpty);
      expect(store.readDraft().isEmpty, isTrue);
    });

    test('ignora carpetas sin metadato legible', () async {
      await seedGarments(store, ['Camisa']);
      final orphan = Directory('${store.garmentsDir.path}/huerfana')..createSync();
      File('${orphan.path}/frente.jpg').writeAsBytesSync(kPhotoBytes);
      final broken = Directory('${store.garmentsDir.path}/rota')..createSync();
      File('${broken.path}/${WardrobeStore.metaFile}').writeAsStringSync('{"id": "rota"}');
      final misplaced = Directory('${store.garmentsDir.path}/otra')..createSync();
      File('${misplaced.path}/${WardrobeStore.metaFile}')
          .writeAsStringSync('{"id": "distinto", "creada": "2026-12-20T06:30:31Z", "nombre": null}');
      expect(store.listGarments().map((garment) => garment.name), ['Camisa']);
    });

    test('cuenta el espacio de las fotos guardadas y las del borrador', () async {
      await seedGarments(store, ['Camisa']);
      await store.importPhoto(writePhoto(photos, 'f').path, GarmentSide.front);
      expect(store.photoBytes(), kPhotoBytes.length * 3);
    });
  });
}
