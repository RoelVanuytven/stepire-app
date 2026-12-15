import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/install_progress.dart';
import 'package:stepire_app/services/link_service.dart';
import 'package:stepire_app/viewmodels/app_update_view_model.dart';
import 'package:stepire_app/widgets/update_progress_widget.dart';

/// Scherm "Nieuwe versie": staat vóór de app zolang een verplichte update
/// niet geïnstalleerd is. Eén knop downloadt en installeert; lukt dat niet,
/// dan kan het ook via de browser. Een gewone update heeft ook "Later".
class UpdatePage extends StatelessWidget {
  const UpdatePage({super.key, required this.viewModel, this.links});

  /// Het bijwerken.
  final AppUpdateViewModel viewModel;

  /// Opent de browser (in tests nagemaakt).
  final LinkService? links;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final bool required = viewModel.isRequired;
        final bool failed = viewModel.step == InstallStep.failed;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxFormWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.system_update,
                        size: AppSpacing.xxl * 2,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        required ? 'Nieuwe versie nodig' : 'Nieuwe versie',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        required
                            ? 'Werk Stepire bij om verder te spelen. Het duurt '
                                  'maar even.'
                            : 'Er is een nieuwe versie van Stepire.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Versie ${viewModel.available?.name ?? ''}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      UpdateProgressWidget(
                        step: viewModel.step,
                        percent: viewModel.percent,
                        problem: viewModel.problem,
                      ),
                      FilledButton.icon(
                        onPressed: viewModel.isBusy ? null : viewModel.update,
                        icon: const Icon(Icons.download),
                        label: Text(
                          failed || viewModel.step == InstallStep.installing
                              ? 'Opnieuw proberen'
                              : 'Bijwerken',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => _openInBrowser(context),
                        child: const Text('Download in de browser'),
                      ),
                      if (!required)
                        TextButton(
                          onPressed: viewModel.postpone,
                          child: const Text('Later'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openInBrowser(BuildContext context) async {
    final String? url = viewModel.available?.apkUrl;
    if (url == null) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool opened = await (links ?? LinkService()).open(url);
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('De browser kon niet geopend worden.')),
      );
    }
  }
}
