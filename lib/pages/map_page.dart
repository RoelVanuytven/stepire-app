import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/coming_soon_widget.dart';

/// Scherm Kaart: de spelkaart met de straten in de kleur van hun eigenaar (plakje 3).
class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kaart')),
      body: const SafeArea(
        child: ComingSoonWidget(
          icon: Icons.map_outlined,
          what: 'De kaart met jouw rijk',
        ),
      ),
    );
  }
}
