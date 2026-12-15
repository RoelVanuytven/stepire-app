import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Toont een melding met icoon in het midden van het scherm: voor een fout,
/// een lege lijst of een onderdeel dat nog komt. Optioneel met een actieknop.
class MessageWidget extends StatelessWidget {
  const MessageWidget({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  /// Icoon boven de titel.
  final IconData icon;

  /// Korte titel, bv. 'Geen verbinding'.
  final String title;

  /// Extra uitleg onder de titel.
  final String? message;

  /// Tekst op de knop, bv. 'Opnieuw proberen'.
  final String? actionLabel;

  /// Wat er gebeurt bij een tik op de knop. Zonder callback is er geen knop.
  final VoidCallback? onAction;

  /// Toont het icoon in de foutkleur van het thema.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color iconColor = isError
        ? theme.colorScheme.error
        : theme.colorScheme.primary;

    // Scrollbaar: in een kleine ruimte (bv. onder filters) loopt niets over.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: iconColor),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                message!,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
