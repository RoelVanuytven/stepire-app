import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/district.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/ranking_street_label_widget.dart';

/// Kiest het gebied van een ranking: een gemeente, een deelgemeente van die
/// gemeente, of (vanuit de kaart) één straat.
class AreaPickerWidget extends StatelessWidget {
  const AreaPickerWidget({
    super.key,
    required this.level,
    required this.municipalities,
    required this.municipality,
    required this.district,
    required this.street,
    required this.onMunicipalityChanged,
    required this.onDistrictChanged,
  });

  /// Het gekozen niveau.
  final RankingLevel level;

  /// De gemeenten om uit te kiezen.
  final List<Municipality> municipalities;

  /// De gekozen gemeente.
  final Municipality? municipality;

  /// De gekozen deelgemeente.
  final District? district;

  /// De straat, als het scherm vanuit de kaart kwam.
  final Street? street;

  /// Een andere gemeente gekozen.
  final ValueChanged<Municipality> onMunicipalityChanged;

  /// Een andere deelgemeente gekozen.
  final ValueChanged<District> onDistrictChanged;

  @override
  Widget build(BuildContext context) {
    if (level == RankingLevel.street) {
      return RankingStreetLabelWidget(street: street);
    }
    if (level == RankingLevel.country) {
      return Text(
        'Heel België',
        style: Theme.of(context).textTheme.titleMedium,
      );
    }
    final Municipality? chosen = municipality;
    return Row(
      children: [
        Expanded(
          child: DropdownMenu<Municipality>(
            key: ValueKey('gemeente-${chosen?.municipalityId}'),
            label: Text(
              level == RankingLevel.province
                  ? 'Provincie van gemeente'
                  : 'Gemeente',
            ),
            expandedInsets: EdgeInsets.zero,
            initialSelection: chosen,
            enabled: municipalities.isNotEmpty,
            // Heel België (±565 gemeenten): typen filtert de lijst.
            enableFilter: true,
            requestFocusOnTap: true,
            menuHeight: 320,
            dropdownMenuEntries: [
              for (final Municipality option in municipalities)
                DropdownMenuEntry(value: option, label: option.name),
            ],
            onSelected: (choice) {
              if (choice != null) onMunicipalityChanged(choice);
            },
          ),
        ),
        if (level == RankingLevel.district) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: DropdownMenu<District>(
              key: ValueKey('deelgemeente-${district?.districtId}'),
              label: const Text('Deelgemeente'),
              expandedInsets: EdgeInsets.zero,
              initialSelection: district,
              enabled: (chosen?.districts ?? const []).isNotEmpty,
              dropdownMenuEntries: [
                for (final District option in chosen?.districts ?? const [])
                  DropdownMenuEntry(value: option, label: option.name),
              ],
              onSelected: (choice) {
                if (choice != null) onDistrictChanged(choice);
              },
            ),
          ),
        ],
      ],
    );
  }
}
