import 'package:flutter/material.dart';

/// Ronde knop op de kaart die terugspringt naar de plaats van de speler.
class RecenterButtonWidget extends StatelessWidget {
  const RecenterButtonWidget({super.key, required this.onPressed});

  /// Wat er gebeurt bij een tik.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      // Geen "hero"-animatie: er staat op elk tabblad een eigen scherm.
      heroTag: null,
      tooltip: 'Naar mijn plaats',
      onPressed: onPressed,
      child: const Icon(Icons.my_location),
    );
  }
}
