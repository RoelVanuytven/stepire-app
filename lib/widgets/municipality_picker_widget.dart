import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/widgets/search_field_widget.dart';

/// Zoekveld om de kaart naar een gemeente te laten springen, met de treffers
/// als knoppen. Sinds 0.17.0 speelt Stepire in heel België: zonder zoektekst
/// staan er een paar gemeenten in de buurt, met zoektekst de gemeenten die
/// passen. Handig als de speler zijn plaats niet deelt of ergens anders wil
/// kijken.
class MunicipalityPickerWidget extends StatefulWidget {
  const MunicipalityPickerWidget({
    super.key,
    required this.search,
    required this.onSelected,
  });

  /// Geeft de gemeenten bij een zoektekst (de logica zit in het viewmodel).
  final List<Municipality> Function(String query) search;

  /// De gemeente waarop de speler tikte.
  final ValueChanged<Municipality> onSelected;

  @override
  State<MunicipalityPickerWidget> createState() =>
      _MunicipalityPickerWidgetState();
}

class _MunicipalityPickerWidgetState extends State<MunicipalityPickerWidget> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final List<Municipality> found = widget.search(_query);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SearchFieldWidget(
              label: 'Zoek een gemeente',
              onChanged: (text) => setState(() => _query = text),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (found.isEmpty)
              Text(
                'Geen gemeente gevonden',
                style: Theme.of(context).textTheme.bodySmall,
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.center,
                children: [
                  for (final Municipality municipality in found)
                    ActionChip(
                      avatar: Icon(
                        municipality.loaded
                            ? Icons.place_outlined
                            : Icons.hourglass_empty,
                      ),
                      label: Text(municipality.name),
                      tooltip: municipality.loaded
                          ? 'Ga naar ${municipality.name}'
                          : 'Ga naar ${municipality.name} (kaart wordt '
                                'nog ingeladen)',
                      onPressed: () => widget.onSelected(municipality),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
