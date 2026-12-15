import 'package:flutter/material.dart';
import 'package:stepire_app/viewmodels/radar_view_model.dart';

/// Knop "Radar" rechtsboven op de kaart: zet het radarbeeld aan of uit. Bij
/// aanzetten een korte uitleg over wat je ziet en wat regen oplevert.
class RadarToggleWidget extends StatelessWidget {
  const RadarToggleWidget({super.key, required this.radar});

  /// Radar aan of uit.
  final RadarViewModel radar;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: radar,
      builder: (context, _) => FilterChip(
        avatar: const Icon(Icons.radar),
        label: const Text('Radar'),
        tooltip: radar.isOn ? 'Radar uit' : 'Radar aan',
        selected: radar.isOn,
        showCheckmark: false,
        elevation: 2,
        onSelected: (_) => _toggle(context),
      ),
    );
  }

  void _toggle(BuildContext context) {
    final bool turningOn = !radar.isOn;
    radar.toggle();
    if (!turningOn) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Radar aan: de buien van nu op de kaart. Wandel je in de regen, '
          'dan tellen je punten x1,5.',
        ),
      ),
    );
  }
}
