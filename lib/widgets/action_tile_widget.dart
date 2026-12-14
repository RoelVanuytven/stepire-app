import 'package:flutter/material.dart';

/// Eén regel in een lijst met acties: icoon, titel, optionele uitleg en een
/// pijltje als de actie naar een ander scherm gaat. Met [isDestructive] in
/// de foutkleur (voor verwijderen).
class ActionTileWidget extends StatelessWidget {
  const ActionTileWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.opensPage = false,
    this.isDestructive = false,
  });

  /// Icoon vooraan.
  final IconData icon;

  /// Wat de actie doet, bv. 'Uitloggen'.
  final String title;

  /// Wat er gebeurt bij een tik.
  final VoidCallback onTap;

  /// Korte uitleg onder de titel.
  final String? subtitle;

  /// Toont een pijltje: de actie opent een ander scherm.
  final bool opensPage;

  /// Kleurt icoon en titel in de foutkleur van het thema.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final Color? color = isDestructive
        ? Theme.of(context).colorScheme.error
        : null;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: color == null ? null : TextStyle(color: color)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: opensPage ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }
}
