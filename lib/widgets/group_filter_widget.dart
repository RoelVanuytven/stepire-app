import 'package:flutter/material.dart';

/// Filter boven de groepenlijst: alle groepen of enkel de jouwe.
class GroupFilterWidget extends StatelessWidget {
  const GroupFilterWidget({
    super.key,
    required this.mine,
    required this.onChanged,
  });

  /// `true` = enkel de groepen waar je lid van bent.
  final bool mine;

  /// De gekozen filter.
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment(
          value: false,
          label: Text('Alle groepen'),
          icon: Icon(Icons.public),
        ),
        ButtonSegment(
          value: true,
          label: Text('Mijn groepen'),
          icon: Icon(Icons.person_outline),
        ),
      ],
      selected: {mine},
      onSelectionChanged: (choice) => onChanged(choice.first),
    );
  }
}
