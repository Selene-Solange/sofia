import 'package:flutter_test/flutter_test.dart';
import 'package:sofia/l10n/textos.dart';

import 'support/support.dart';

void main() {
  group('GarmentSide', () {
    test('conoce su lado opuesto y su archivo', () {
      expect(GarmentSide.front.opposite, GarmentSide.back);
      expect(GarmentSide.back.opposite, GarmentSide.front);
      expect(GarmentSide.byFileName(' dorso '), GarmentSide.back);
      expect(GarmentSide.byFileName('lado'), isNull);
    });

    test('usa los rótulos de los diseños', () {
      expect(GarmentSide.front.label, 'Frontal');
      expect(GarmentSide.back.label, 'Trasera');
    });
  });

  group('Garment', () {
    final garment = Garment(
      id: '20261220T063031-123456',
      createdAt: DateTime.utc(2026, 12, 20, 6, 30, 31),
      name: 'Camisa de lino',
    );

    test('va y vuelve por su metadato', () {
      expect(Garment.fromJson(garment.toJson()).toJson(), garment.toJson());
      expect(Garment.fromJson({'id': 'a', 'creada': '2026-12-20T06:30:31.000Z', 'nombre': null}).name, isNull);
    });

    test('normaliza la fecha a UTC al leerla', () {
      final read = Garment.fromJson({'id': 'a', 'creada': '2026-12-20T03:30:31-03:00', 'nombre': null});
      expect(read.createdAt, DateTime.utc(2026, 12, 20, 6, 30, 31));
    });

    test('rechaza un metadato incompleto o con formatos que no corresponden', () {
      expect(() => Garment.fromJson({'id': 'a'}), throwsFormatException);
      expect(() => Garment.fromJson({'creada': '2026-12-20T06:30:31Z'}), throwsFormatException);
      expect(() => Garment.fromJson({'id': '', 'creada': '2026-12-20T06:30:31Z'}), throwsFormatException);
      expect(() => Garment.fromJson({'id': 'a', 'creada': 'ayer'}), throwsFormatException);
      expect(() => Garment.fromJson({'id': 'a', 'creada': '2026-12-20T06:30:31Z', 'nombre': 3}), throwsFormatException);
    });

    test('limpia el nombre y deja sin nombre a uno vacío', () {
      expect(Garment.cleanName('  Saco azul  '), 'Saco azul');
      expect(Garment.cleanName('   '), isNull);
      expect(Garment.cleanName(null), isNull);
      expect(garment.displayName, 'Camisa de lino');
      expect(garment.copyWith(name: null).displayName, Textos.unnamedGarment);
    });
  });

  group('Draft', () {
    test('sabe qué lado falta', () {
      expect(const Draft().isEmpty, isTrue);
      expect(const Draft().missingSide, GarmentSide.front);
      expect(const Draft(front: true).missingSide, GarmentSide.back);
      expect(const Draft(front: true, back: true).missingSide, isNull);
      expect(const Draft(front: true, back: true).isComplete, isTrue);
      expect(const Draft(back: true).photoCount, 1);
    });
  });

  group('WardrobeStyle', () {
    test('lee un estilo por su identificador y vuelve al predeterminado si no existe', () {
      expect(WardrobeStyle.byId('noir'), WardrobeStyle.noir);
      expect(WardrobeStyle.byId(' Bloom '), WardrobeStyle.bloom);
      expect(WardrobeStyle.byId('minimal'), isNull);
      expect(WardrobeStyle.parse('minimal'), WardrobeStyle.defaultStyle);
      expect(WardrobeStyle.defaultStyle, WardrobeStyle.elegance);
    });

    test('son cinco, con los nombres de los diseños', () {
      expect(WardrobeStyle.values.map((style) => style.label), ['Elegance', 'Noir', 'Bloom', 'Muse', 'Natural']);
    });
  });
}
