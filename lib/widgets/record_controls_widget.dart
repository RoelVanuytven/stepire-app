import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/record_status.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// De knop onder de kaart tijdens het opnemen: Start, Stoppen of Opnieuw
/// versturen, afhankelijk van waar de opname staat.
class RecordControlsWidget extends StatelessWidget {
  const RecordControlsWidget({
    super.key,
    required this.status,
    required this.canRetrySave,
    required this.onStart,
    required this.onStop,
    required this.onRetrySave,
    this.onPause,
    this.onResume,
  });

  /// Waar de opname staat.
  final RecordStatus status;

  /// `true` als er een wandeling klaarstaat die niet verstuurd raakte.
  final bool canRetrySave;

  /// De opname starten.
  final VoidCallback onStart;

  /// De opname stoppen en versturen.
  final VoidCallback onStop;

  /// Opnieuw versturen na een fout.
  final VoidCallback onRetrySave;

  /// Pauzeren tijdens het opnemen (zonder: geen pauzeknop).
  final VoidCallback? onPause;

  /// Verdergaan na een pauze.
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      RecordStatus.recording when onPause != null => _withSecond(
        OutlinedButton.icon(
          onPressed: onPause,
          icon: const Icon(Icons.pause),
          label: const Text('Pauze'),
        ),
      ),
      RecordStatus.paused => _withSecond(
        OutlinedButton.icon(
          onPressed: onResume,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Hervatten'),
        ),
      ),
      RecordStatus.recording => PrimaryButtonWidget(
        label: 'Stoppen en bewaren',
        icon: Icons.stop,
        onPressed: onStop,
      ),
      RecordStatus.saving || RecordStatus.saved => const PrimaryButtonWidget(
        label: 'Bewaren…',
        isLoading: true,
        onPressed: null,
      ),
      RecordStatus.error when canRetrySave => PrimaryButtonWidget(
        label: 'Opnieuw versturen',
        icon: Icons.refresh,
        onPressed: onRetrySave,
      ),
      _ => PrimaryButtonWidget(
        label: 'Start',
        icon: Icons.play_arrow,
        onPressed: onStart,
      ),
    };
  }

  /// [second] naast de knop "Stoppen en bewaren".
  Widget _withSecond(Widget second) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(height: AppSpacing.minTapTarget, child: second),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 2,
          child: PrimaryButtonWidget(
            label: 'Stoppen en bewaren',
            icon: Icons.stop,
            onPressed: onStop,
          ),
        ),
      ],
    );
  }
}
