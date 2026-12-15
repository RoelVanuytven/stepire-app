import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/privacy_zone_view_model.dart';

/// Kaart "Privacyzone" in het profiel: binnen 200 m van je huis gaan geen
/// GPS-punten naar de server.
class PrivacyZoneCardWidget extends StatelessWidget {
  const PrivacyZoneCardWidget({super.key, required this.viewModel});

  /// De privacyzone.
  final PrivacyZoneViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final bool isSet = viewModel.zone != null;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      isSet ? Icons.home : Icons.home_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text('Privacyzone', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isSet
                      ? 'Aan: binnen 200 m van je huis gaan geen GPS-punten '
                            'naar de server. Je zone staat enkel op je gsm.'
                      : 'Sta je thuis? Stel de zone hier in: binnen 200 m '
                            'gaan dan geen GPS-punten naar de server.',
                  style: theme.textTheme.bodyMedium,
                ),
                if (viewModel.message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    viewModel.message!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: viewModel.isBusy
                        ? null
                        : (isSet ? viewModel.clear : viewModel.setHere),
                    child: Text(isSet ? 'Zone wissen' : 'Mijn huis is hier'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
