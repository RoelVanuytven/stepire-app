import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/formatters.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/offline_municipality.dart';
import 'package:stepire_app/viewmodels/offline_view_model.dart';
import 'package:stepire_app/widgets/search_field_widget.dart';

/// Kaart "Offline" in het profiel: per gemeente downloaden of wissen. Met een
/// gedownloade gemeente werken de kaart en het opnemen ook zonder netwerk.
class OfflineCardWidget extends StatelessWidget {
  const OfflineCardWidget({super.key, required this.viewModel});

  /// De offline gemeenten.
  final OfflineViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Offline', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Download mijn gemeente: de kaart en het opnemen werken dan '
                'ook zonder netwerk.',
                style: theme.textTheme.bodyMedium,
              ),
              if (viewModel.errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  viewModel.errorMessage!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              SearchFieldWidget(
                label: 'Zoek je gemeente',
                onChanged: viewModel.search,
              ),
              for (final Municipality municipality
                  in viewModel.visibleMunicipalities)
                _row(context, municipality),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Municipality municipality) {
    final OfflineMunicipality? saved = viewModel.offlineOf(
      municipality.municipalityId,
    );
    final bool busy = viewModel.busyId == municipality.municipalityId;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        saved == null ? Icons.cloud_download_outlined : Icons.offline_pin,
        color: saved == null ? null : Theme.of(context).colorScheme.secondary,
      ),
      title: Text(municipality.name),
      subtitle: saved == null
          ? null
          : Text(
              '${saved.streetCount} straten · '
              '${Formatters.dateTime(saved.savedAt)}',
            ),
      trailing: busy
          ? const SizedBox.square(
              dimension: AppSpacing.xl,
              child: CircularProgressIndicator(),
            )
          : TextButton(
              onPressed: saved == null
                  ? () => viewModel.download(municipality)
                  : () => viewModel.remove(municipality.municipalityId),
              child: Text(saved == null ? 'Download' : 'Wissen'),
            ),
    );
  }
}
