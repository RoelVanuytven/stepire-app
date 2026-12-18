import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/action_tile_widget.dart';

/// Kaart met de acties van het profiel: spelregels, aanpassen, uitloggen en
/// account verwijderen. Wat elke actie doet, beslist het scherm (callbacks).
class ProfileActionsWidget extends StatelessWidget {
  const ProfileActionsWidget({
    super.key,
    required this.onHelp,
    required this.onEdit,
    required this.onLogout,
    required this.onDelete,
  });

  /// Opent *Hoe werkt Stepire?*.
  final VoidCallback onHelp;

  /// Opent het scherm Profiel aanpassen.
  final VoidCallback onEdit;

  /// Logt uit (na bevestiging).
  final VoidCallback onLogout;

  /// Verwijdert het account (na bevestiging).
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ActionTileWidget(
            icon: Icons.help_outline,
            title: 'Hoe werkt Stepire?',
            subtitle: 'Punten, eigenaars en bonussen',
            opensPage: true,
            onTap: onHelp,
          ),
          const Divider(height: 1),
          ActionTileWidget(
            icon: Icons.edit_outlined,
            title: 'Profiel aanpassen',
            subtitle: 'Spelersnaam en kleur',
            opensPage: true,
            onTap: onEdit,
          ),
          const Divider(height: 1),
          ActionTileWidget(
            icon: Icons.logout,
            title: 'Uitloggen',
            onTap: onLogout,
          ),
          const Divider(height: 1),
          ActionTileWidget(
            icon: Icons.delete_outline,
            title: 'Account verwijderen',
            isDestructive: true,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
