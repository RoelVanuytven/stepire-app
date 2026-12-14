import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/coming_soon_widget.dart';

/// Scherm Groepen: groepen aanmaken, aanpassen, verwijderen en erbij aansluiten (plakje 5).
class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Groepen')),
      body: const SafeArea(
        child: ComingSoonWidget(
          icon: Icons.groups_outlined,
          what: 'Je groepen',
        ),
      ),
    );
  }
}
