import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/empire_share.dart';

/// "Jouw rijk": per gemeente welk deel je bezit, met een balk. Handelt de
/// vier toestanden af: laden, fout, leeg en gevuld.
class EmpireSharesWidget extends StatelessWidget {
  const EmpireSharesWidget({
    super.key,
    required this.shares,
    required this.isLoading,
    this.errorMessage,
    this.onRetry,
  });

  /// Je deel per gemeente.
  final List<EmpireShare> shares;

  /// `true` zolang de gemeenten geladen worden.
  final bool isLoading;

  /// Foutmelding, of null.
  final String? errorMessage;

  /// Opnieuw proberen na een fout.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Jouw rijk per gemeente', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            ..._content(context),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (isLoading) {
      return const [LinearProgressIndicator()];
    }
    if (errorMessage != null) {
      return [
        Text(errorMessage!, style: TextStyle(color: theme.colorScheme.error)),
        if (onRetry != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onRetry,
              child: const Text('Opnieuw proberen'),
            ),
          ),
      ];
    }
    if (shares.isEmpty) {
      return [
        Text(
          'Je bezit nog geen straten. Wandel een straat om ze te veroveren.',
          style: theme.textTheme.bodyMedium,
        ),
      ];
    }
    return [
      for (final EmpireShare share in shares) ...[
        Row(
          children: [
            Expanded(child: Text(share.name, style: theme.textTheme.bodyLarge)),
            Text(
              share.percentLabel == null
                  ? Formatters.distance(share.empireMeters)
                  : '${Formatters.distance(share.empireMeters)} · '
                        '${share.percentLabel}',
              style: theme.textTheme.bodyLarge,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LinearProgressIndicator(
          value: share.fraction,
          minHeight: AppSpacing.sm,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
  }
}
