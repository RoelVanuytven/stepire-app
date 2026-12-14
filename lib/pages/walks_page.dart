import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/coming_soon_widget.dart';

/// Scherm Wandelingen: een wandeling starten en je eigen wandelingen beheren (plakje 4).
class WalksPage extends StatelessWidget {
  const WalksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wandelingen')),
      body: const SafeArea(
        child: ComingSoonWidget(
          icon: Icons.directions_walk,
          what: 'Je wandelingen',
        ),
      ),
    );
  }
}
