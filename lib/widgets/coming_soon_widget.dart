import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/message_widget.dart';

/// Tijdelijke inhoud voor een scherm dat in een later plakje gebouwd wordt.
class ComingSoonWidget extends StatelessWidget {
  const ComingSoonWidget({super.key, required this.icon, required this.what});

  /// Icoon van het onderdeel.
  final IconData icon;

  /// Wat hier komt, bv. 'De kaart met jouw rijk'.
  final String what;

  @override
  Widget build(BuildContext context) {
    return MessageWidget(
      icon: icon,
      title: 'Nog even geduld',
      message: '$what komt in een volgende stap.',
    );
  }
}
