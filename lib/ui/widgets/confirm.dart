import 'package:material_ui/material_ui.dart';

import '../../l10n/textos.dart';

/// Pide confirmación antes de una acción que no se puede deshacer. Devuelve si
/// la persona confirmó.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(Textos.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Pide un texto con un único campo. Devuelve lo escrito, o `null` si se
/// canceló.
Future<String?> askText(
  BuildContext context, {
  required String title,
  required String label,
  required String hint,
  required String confirmLabel,
  String initial = '',
  int maxLength = 60,
}) async {
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: maxLength,
        decoration: InputDecoration(labelText: label, hintText: hint),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(Textos.cancel)),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(confirmLabel)),
      ],
    ),
  );
  // El campo se desarma con el diálogo; el controlador se puede soltar después.
  WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  return result;
}
