import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    return switch (status) {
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
}
