import 'package:flutter/material.dart';
import 'package:stepire_app/models/walk_sort.dart';

/// Kiezen hoe de wandelingen gesorteerd zijn: op datum of op punten.
class WalkSortWidget extends StatelessWidget {
  const WalkSortWidget({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// De huidige sortering.
  final WalkSort selected;

  /// De gekozen sortering.
  final ValueChanged<WalkSort> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<WalkSort>(
      segments: const [
        ButtonSegment(
          value: WalkSort.date,
          label: Text('Nieuwste'),
          icon: Icon(Icons.schedule),
        ),
        ButtonSegment(
          value: WalkSort.points,
          label: Text('Meeste punten'),
          icon: Icon(Icons.emoji_events_outlined),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (choice) => onChanged(choice.first),
    );
  }
}
