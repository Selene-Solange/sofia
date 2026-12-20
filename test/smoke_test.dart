import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofia/app.dart';
import 'package:sofia/l10n/textos.dart';

import 'support/support.dart';

Future<void> _loadFonts() async {
  final dmSans = FontLoader('DM Sans')
    ..addFont(rootBundle.load('assets/fonts/DMSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/DMSans-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/DMSans-SemiBold.ttf'));
  final newsreader = FontLoader('Newsreader')
    ..addFont(rootBundle.load('assets/fonts/Newsreader-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Newsreader-Bold.ttf'));
  await Future.wait([dmSans.load(), newsreader.load()]);
}

void main() {
  testWidgets('la app abre en el armario y permite recorrer las solapas', (tester) async {
    await tester.runAsync(_loadFonts);
    usePhoneSize(tester);
    final documents = temporaryDirectory();
    final picker = FakePhotoPicker();
    final wardrobe = WardrobeController(
      store: WardrobeStore(Directory('${documents.path}/armario')),
      picker: picker,
    );
    await tester.runAsync(wardrobe.load);
    final styles = StyleController(StyleStore(File('${documents.path}/estilo')));

    await tester.pumpWidget(SofiaApp(styles: styles, wardrobe: wardrobe));
    await tester.pumpAndSettle();

    expect(find.text(Textos.appTitle), findsOneWidget);
    expect(find.text(Textos.wardrobeTitle), findsOneWidget);
    expect(find.text(Textos.emptyTitle), findsOneWidget);

    await tester.tap(find.text(Textos.tabStyles));
    await tester.pumpAndSettle();
    expect(find.text(Textos.stylesIntro), findsOneWidget);

    await tester.tap(find.text(Textos.tabSettings));
    await tester.pumpAndSettle();
    expect(find.text(Textos.storageTitle), findsOneWidget);

    await tester.tap(find.text(Textos.tabWardrobe));
    await tester.pumpAndSettle();
    expect(find.text(Textos.emptyTitle), findsOneWidget);

    await tearDownApp(tester);
  });
}
