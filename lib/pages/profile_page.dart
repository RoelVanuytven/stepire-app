import 'package:flutter/material.dart';
import 'package:stepire_app/config/api_config.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/pages/edit_profile_page.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/status_service.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/backend_status_widget.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/profile_header_widget.dart';

/// Scherm Profiel: je gegevens, profiel aanpassen, uitloggen en je account
/// verwijderen (met bevestiging).
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.statusService});

  /// Service voor de verbindingstest. In tests geef je hier een nagemaakte mee.
  final StatusService? statusService;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isDeleting = false;

  Future<void> _refresh() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await AuthScopeWidget.read(context).refreshProfile();
    } on ApiException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  void _openEdit(Player player) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => EditProfilePage(player: player)),
    );
  }

  Future<void> _logout() async {
    final AuthViewModel viewModel = AuthScopeWidget.read(context);
    final bool isConfirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Uitloggen?',
      message: 'Je kan daarna opnieuw inloggen met je e-mailadres.',
      confirmLabel: 'Uitloggen',
    );
    if (isConfirmed) {
      await viewModel.logout();
    }
  }

  Future<void> _deleteAccount() async {
    final AuthViewModel viewModel = AuthScopeWidget.read(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool isConfirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Account verwijderen?',
      message:
          'Je account en je gegevens worden definitief gewist. '
          'Dit kan je niet ongedaan maken.',
      confirmLabel: 'Verwijderen',
      isDestructive: true,
    );
    if (!isConfirmed || !mounted) return;

    setState(() {
      _isDeleting = true;
    });
    try {
      await viewModel.deleteAccount();
      messenger.showSnackBar(
        const SnackBar(content: Text('Je account is verwijderd')),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
      });
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Player? player = AuthScopeWidget.of(context).player;

    return Scaffold(
      appBar: AppBar(title: const Text('Profiel')),
      body: SafeArea(
        child: player == null || _isDeleting
            ? const LoadingWidget()
            : RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ProfileHeaderWidget(player: player),
                    const SizedBox(height: 16),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: const Text('Profiel aanpassen'),
                            subtitle: const Text('Spelersnaam en kleur'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _openEdit(player),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(Icons.logout),
                            title: const Text('Uitloggen'),
                            onTap: _logout,
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Icon(
                              Icons.delete_outline,
                              color: theme.colorScheme.error,
                            ),
                            title: Text(
                              'Account verwijderen',
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                            onTap: _deleteAccount,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BackendStatusWidget(statusService: widget.statusService),
                    const SizedBox(height: 8),
                    Text(
                      'Server: ${ApiConfig.baseUrl}',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
