import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/support.dart';

void main() {
  test('sin preferencia guardada arranca con Elegance', () {
    final controller = StyleController(StyleStore(File('${temporaryDirectory().path}/estilo')));
    expect(controller.style, WardrobeStyle.defaultStyle);
  });

  test('recuerda el estilo guardado', () {
    final file = File('${temporaryDirectory().path}/estilo')..writeAsStringSync('natural');
    expect(StyleController(StyleStore(file)).style, WardrobeStyle.natural);
  });

  test('una preferencia ilegible vuelve al estilo por defecto', () {
    final file = File('${temporaryDirectory().path}/estilo')..writeAsStringSync('minimal');
    expect(StyleController(StyleStore(file)).style, WardrobeStyle.defaultStyle);
  });

  test('elegir un estilo lo aplica, avisa y lo guarda en el disco', () async {
    final file = File('${temporaryDirectory().path}/estilo');
    final controller = StyleController(StyleStore(file));
    final changes = <WardrobeStyle>[];
    controller.addListener(() => changes.add(controller.style));

    await controller.select(WardrobeStyle.noir);

    expect(controller.style, WardrobeStyle.noir);
    expect(changes, [WardrobeStyle.noir]);
    expect(file.readAsStringSync(), 'noir');
    expect(StyleController(StyleStore(file)).style, WardrobeStyle.noir);
  });

  test('elegir el estilo que ya está no hace nada', () async {
    final file = File('${temporaryDirectory().path}/estilo');
    final controller = StyleController(StyleStore(file));
    var notified = false;
    controller.addListener(() => notified = true);

    await controller.select(WardrobeStyle.defaultStyle);

    expect(notified, isFalse);
    expect(file.existsSync(), isFalse);
  });
}
