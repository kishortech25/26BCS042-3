import 'package:material_ui/material_ui.dart';

/// Prompts for explicit confirmation before sensitive changes
/// (e.g., changing an animal's adoption status or editing important records).
Future<bool> showSensitiveChangeConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm Change',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
