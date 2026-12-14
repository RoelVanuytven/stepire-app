import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Kaartje met een melding boven op de spelkaart, bv. als er op deze plaats
/// geen straten van het spel liggen. De kaart eronder blijft zichtbaar.
class MapNoticeWidget extends StatelessWidget {
  const MapNoticeWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Icoon boven de titel.
  final IconData icon;

  /// Korte titel.
  final String title;

  /// Uitleg onder de titel.
  final String message;

  /// Tekst op de knop.
  final String? actionLabel;

  /// Wat er gebeurt bij een tik op de knop. Zonder callback is er geen knop.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSpacing.maxFormWidth),
      child: Card(
        margin: const EdgeInsets.all(AppSpacing.xl),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: AppSpacing.xxl,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
