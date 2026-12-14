import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// De vaste opbouw van een formulierscherm: titelbalk, veilige randen,
/// scrollbaar (ook met het toetsenbord open) en een maximale breedte.
/// Welkom, inloggen, registreren en profiel aanpassen gebruiken dit, zodat
/// ze er hetzelfde uitzien.
class FormPageWidget extends StatelessWidget {
  const FormPageWidget({
    super.key,
    required this.title,
    required this.children,
    this.centerVertically = true,
  });

  /// Titel in de balk bovenaan.
  final String title;

  /// De inhoud, onder elkaar en over de volle breedte.
  final List<Widget> children;

  /// Zet de inhoud verticaal in het midden als er plaats over is.
  final bool centerVertically;

  @override
  Widget build(BuildContext context) {
    final Widget content = SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxFormWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: centerVertically
            ? Center(child: content)
            : Align(alignment: Alignment.topCenter, child: content),
      ),
    );
  }
}
