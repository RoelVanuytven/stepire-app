import 'package:flutter/material.dart';

/// Dialoog die om bevestiging vraagt voor iets dat niet terug te draaien is,
/// zoals verwijderen. Toon hem met [ConfirmDialogWidget.show]; je krijgt
/// `true` terug als de speler bevestigt.
class ConfirmDialogWidget extends StatelessWidget {
  const ConfirmDialogWidget({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Annuleren',
    this.isDestructive = false,
  });

  /// Korte vraag, bv. 'Account verwijderen?'.
  final String title;

  /// Uitleg over wat er gebeurt.
  final String message;

  /// Tekst op de bevestigknop, bv. 'Verwijderen'.
  final String confirmLabel;

  /// Tekst op de knop om terug te keren.
  final String cancelLabel;

  /// Kleurt de bevestigknop in de foutkleur (voor verwijderen).
  final bool isDestructive;

  /// Toont de dialoog. Geeft `true` bij bevestigen, anders `false` (ook als
  /// de speler naast de dialoog tikt).
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool isDestructive = false,
  }) async {
    final bool? isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialogWidget(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        isDestructive: isDestructive,
      ),
    );
    return isConfirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        TextButton(
          style: isDestructive
              ? TextButton.styleFrom(foregroundColor: colors.error)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
