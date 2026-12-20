import 'package:material_ui/material_ui.dart';

import '../../theme/sofia_theme.dart';

/// Una tarjeta de los diseños: esquinas redondeadas, borde fino y, según el
/// estilo, el color de tarjeta que le corresponde. Responde al toque con una
/// onda recortada por la forma.
class SofiaCard extends StatelessWidget {
  const SofiaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.radius = SofiaTheme.cardRadius,
    this.shadow = false,
    this.busy = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;

  /// Si lleva la sombra suave de los diseños Bloom y Muse.
  final bool shadow;

  /// Si muestra la barra de progreso de una operación en curso.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: palette[PaletteRole.cardBorder]),
    );
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 6, offset: const Offset(0, 2))] : null,
      ),
      child: Material(
        color: palette[PaletteRole.card],
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(padding: padding, child: child),
              if (busy)
                const LinearProgressIndicator(minHeight: 2, backgroundColor: Color(0x00000000)),
            ],
          ),
        ),
      ),
    );
  }
}
