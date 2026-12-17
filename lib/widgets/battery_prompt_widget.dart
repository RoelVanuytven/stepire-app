import 'package:flutter/material.dart';
import 'package:stepire_app/services/battery_service.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';

/// Vraagt bij de eerste opname of Stepire zonder batterijoptimalisatie mag
/// werken, zodat de opname blijft lopen met het scherm uit.
class BatteryPromptWidget {
  const BatteryPromptWidget._();

  /// Toont de vraag als dat nodig is en opent dan de instellingen.
  static Future<void> askIfNeeded(
    BuildContext context,
    BatteryService? battery,
  ) async {
    if (battery == null || !await battery.shouldAsk() || !context.mounted) {
      return;
    }
    final bool open = await ConfirmDialogWidget.show(
      context,
      title: 'Opname met het scherm uit',
      message:
          'Je gsm kan Stepire stilleggen om batterij te sparen: dan telt je '
          'wandeling niet. Tik op Toestaan in het volgende venster, dan '
          'blijft de opname lopen met de gsm in je zak.',
      confirmLabel: 'Verder',
    );
    if (open) await battery.openSettings();
  }
}
