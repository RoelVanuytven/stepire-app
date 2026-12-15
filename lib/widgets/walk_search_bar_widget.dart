import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/search_field_widget.dart';

/// Zoekveld boven de lijst met wandelingen: het algemene
/// [SearchFieldWidget] met het label voor wandelingen.
class WalkSearchBarWidget extends StatelessWidget {
  const WalkSearchBarWidget({super.key, required this.onChanged});

  /// De nieuwe zoektekst, bij elke letter.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SearchFieldWidget(label: 'Zoeken op naam', onChanged: onChanged);
  }
}
