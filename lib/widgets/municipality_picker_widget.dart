import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/municipality.dart';

/// Rij knoppen om de kaart naar een gemeente van het speelgebied te laten
/// springen. Handig als de speler buiten het speelgebied is of zijn plaats
/// niet deelt.
class MunicipalityPickerWidget extends StatelessWidget {
  const MunicipalityPickerWidget({
    super.key,
    required this.municipalities,
    required this.onSelected,
  });

  /// De gemeenten om uit te kiezen.
  final List<Municipality> municipalities;

  /// De gemeente waarop de speler tikte.
  final ValueChanged<Municipality> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      alignment: WrapAlignment.center,
      children: [
        for (final Municipality municipality in municipalities)
          ActionChip(
            avatar: const Icon(Icons.place_outlined),
            label: Text(municipality.name),
            tooltip: 'Ga naar ${municipality.name}',
            onPressed: () => onSelected(municipality),
          ),
      ],
    );
  }
}
