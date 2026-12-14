import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Smalle balk boven op de kaart die zegt wat er aan de hand is: er worden
/// nog straten geladen, of een deel kon niet geladen worden (met een knop om
/// het opnieuw te proberen). Is er niets te melden, dan is de balk er niet.
class MapStatusWidget extends StatelessWidget {
  const MapStatusWidget({
    super.key,
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
  });

  /// `true` terwijl er straten opgehaald worden.
  final bool isLoading;

  /// `true` als een deel van de straten niet opgehaald kon worden.
  final bool hasError;

  /// Probeert de ontbrekende straten opnieuw.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!isLoading && !hasError) {
      return const SizedBox.shrink();
    }
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox.square(
                dimension: AppSpacing.lg,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(Icons.cloud_off, color: theme.colorScheme.error),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                isLoading ? 'Straten laden…' : 'Niet alle straten geladen',
                style: theme.textTheme.bodyMedium,
              ),
            ),
            if (!isLoading) ...[
              const SizedBox(width: AppSpacing.sm),
              TextButton(onPressed: onRetry, child: const Text('Opnieuw')),
            ],
          ],
        ),
      ),
    );
  }
}
