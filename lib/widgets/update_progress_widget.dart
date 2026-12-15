import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/install_progress.dart';

/// Waar het bijwerken staat: downloadbalk met %, de uitleg bij het
/// installatiescherm van Android, of wat er misging. Niets als het bijwerken
/// nog niet gestart is.
class UpdateProgressWidget extends StatelessWidget {
  const UpdateProgressWidget({
    super.key,
    required this.step,
    this.percent,
    this.problem,
  });

  /// De stap, of null.
  final InstallStep? step;

  /// Voortgang van de download (0–100).
  final int? percent;

  /// Wat er misging.
  final InstallProblem? problem;

  /// De uitleg bij een probleem.
  static String messageFor(InstallProblem? problem) => switch (problem) {
    InstallProblem.permission =>
      'Android laat Stepire nog geen apps installeren. Zet "Toestaan van deze '
          'bron" aan voor Stepire en probeer opnieuw.',
    InstallProblem.checksum =>
      'Het gedownloade bestand klopte niet. Probeer opnieuw.',
    InstallProblem.install =>
      'Installeren lukte niet. Is er genoeg vrije ruimte op je gsm?',
    InstallProblem.download || null =>
      'Downloaden lukte niet. Controleer je verbinding en probeer opnieuw.',
  };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Widget? content = switch (step) {
      null => null,
      InstallStep.downloading => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: (percent ?? 0) / 100),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Downloaden… ${percent ?? 0}%',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
      InstallStep.installing => Text(
        'Tik in het scherm van Android op "Installeren" of "Updaten".',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium,
      ),
      InstallStep.failed => Text(
        messageFor(problem),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    };
    if (content == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: content,
    );
  }
}
