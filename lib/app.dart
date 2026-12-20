import 'package:material_ui/material_ui.dart';

import 'domain/wardrobe_style.dart';
import 'l10n/textos.dart';
import 'state/style_controller.dart';
import 'state/wardrobe_controller.dart';
import 'theme/sofia_theme.dart';
import 'ui/shell/home_shell.dart';

/// La aplicación. El tema cambia con el estilo elegido y Material se anima
/// entre uno y otro.
class SofiaApp extends StatelessWidget {
  const SofiaApp({super.key, required this.styles, required this.wardrobe});

  final StyleController styles;
  final WardrobeController wardrobe;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: styles,
      builder: (context, _) => MaterialApp(
        title: Textos.appTitle,
        debugShowCheckedModeBanner: false,
        theme: SofiaTheme.data(styles.style),
        locale: const Locale('es', 'AR'),
        supportedLocales: const [Locale('es', 'AR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: HomeShell(styles: styles, wardrobe: wardrobe),
      ),
    );
  }
}

/// Lo que se ve cuando el teléfono no deja abrir el almacenamiento: no hay
/// armario que mostrar, así que se dice en vez de arrancar vacío.
class StorageUnavailableApp extends StatelessWidget {
  const StorageUnavailableApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Textos.appTitle,
      theme: SofiaTheme.data(WardrobeStyle.defaultStyle),
      locale: const Locale('es', 'AR'),
      supportedLocales: const [Locale('es', 'AR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sd_card_alert_outlined, size: 44, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(
                    Textos.storageUnavailable,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
