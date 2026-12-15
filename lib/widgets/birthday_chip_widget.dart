import 'package:flutter/material.dart';
import 'package:stepire_app/models/street_birthday.dart';

/// "Jarig vandaag: x3" (of "Jubileum vandaag: x5") bij een straat, met wie of
/// wat er jarig is als uitleg.
class BirthdayChipWidget extends StatelessWidget {
  const BirthdayChipWidget({super.key, required this.birthday});

  /// De verjaardag.
  final StreetBirthday birthday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String label = birthday.isJubilee
        ? 'Jubileum vandaag: x${birthday.multiplier}'
        : 'Jarig vandaag: x${birthday.multiplier}';
    return Tooltip(
      message: birthday.description,
      child: Chip(
        avatar: Icon(Icons.cake, color: colors.primary),
        label: Text(label),
      ),
    );
  }
}
