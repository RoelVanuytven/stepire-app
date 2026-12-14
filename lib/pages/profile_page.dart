import 'package:flutter/material.dart';
import 'package:stepire_app/config/api_config.dart';
import 'package:stepire_app/services/status_service.dart';
import 'package:stepire_app/widgets/backend_status_widget.dart';

/// Scherm Profiel: toont nu het logo en of de server bereikbaar is. Inloggen
/// en je eigen gegevens komen erbij in plakje 2.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.statusService});

  /// Service voor de verbindingstest. In tests geef je hier een nagemaakte mee.
  final StatusService? statusService;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profiel')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Image.asset(
              'assets/logo/stepire-wordmark.png',
              height: 72,
              semanticLabel: 'Stepire',
            ),
            const SizedBox(height: 8),
            Text(
              'Wandel. Verover. Regeer.',
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            BackendStatusWidget(statusService: statusService),
            const SizedBox(height: 8),
            Text(
              'Server: ${ApiConfig.baseUrl}',
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
