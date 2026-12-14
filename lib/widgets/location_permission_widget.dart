import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Legt uit waarom Stepire de plaats van de speler vraagt, vóór Android de
/// eigenlijke vraag toont. Zo weet de speler waarvoor hij ja zegt.
///
/// Zei de speler eerder "niet meer vragen" ([isDeniedForever]), dan kan
/// Android de vraag niet meer tonen en leidt de knop naar de instellingen.
class LocationPermissionWidget extends StatelessWidget {
  const LocationPermissionWidget({
    super.key,
    required this.isDeniedForever,
    required this.onAllow,
    required this.onOpenSettings,
    required this.onSkip,
  });

  /// `true` als de toestemming enkel nog in de instellingen te geven is.
  final bool isDeniedForever;

  /// De speler wil zijn plaats delen.
  final VoidCallback onAllow;

  /// De speler wil naar de instellingen van het toestel.
  final VoidCallback onOpenSettings;

  /// De speler wil de kaart bekijken zonder zijn plaats te delen.
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxFormWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.my_location,
                size: AppSpacing.xxl * 2,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Waar ben je?',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Stepire gebruikt je plaats om de kaart rond jou te tonen en '
                'later om je wandelingen te tellen. Je plaats wordt enkel '
                'gebruikt terwijl je de app open hebt.',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              if (isDeniedForever) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Je hebt de toestemming eerder geweigerd. Zet ze aan in de '
                  'instellingen van je toestel: Machtigingen > Locatie.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButtonWidget(
                label: isDeniedForever
                    ? 'Instellingen openen'
                    : 'Locatie toestaan',
                icon: isDeniedForever ? Icons.settings : Icons.location_on,
                onPressed: isDeniedForever ? onOpenSettings : onAllow,
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: onSkip,
                child: const Text('Verder zonder locatie'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
