import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/privacy_zone_card_widget.dart';
import 'package:stepire_app/viewmodels/privacy_zone_view_model.dart';
import 'package:stepire_app/services/privacy_zone_store.dart';
import 'package:stepire_app/services/geolocator_location_service.dart';
import 'package:stepire_app/widgets/badges_card_widget.dart';
import 'package:stepire_app/viewmodels/badges_view_model.dart';
import 'package:stepire_app/services/game_service.dart';
import 'package:stepire_app/widgets/offline_card_widget.dart';
import 'package:stepire_app/viewmodels/offline_view_model.dart';
import 'package:stepire_app/services/offline_services.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/config/api_config.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/pages/edit_profile_page.dart';
import 'package:stepire_app/pages/help_page.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/status_service.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/viewmodels/empire_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/backend_status_widget.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/empire_shares_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/profile_actions_widget.dart';
import 'package:stepire_app/widgets/profile_header_widget.dart';
import 'package:stepire_app/widgets/shield_card_widget.dart';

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
  EmpireViewModel? _empire;
  OfflineViewModel? _offline;
  BadgesViewModel? _badges;
  PrivacyZoneViewModel? _privacy;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_empire == null) {
      final AuthViewModel auth = AuthScopeWidget.read(context);
      _empire = EmpireViewModel(
        mapService: MapService(apiClient: auth.apiClient),
      )..load();
      _badges = BadgesViewModel(
        gameService: GameService(apiClient: auth.apiClient),
      )..load();
      final PrivacyZoneStore? privacy = OfflineServices.privacy;
      if (privacy != null) {
        _privacy = PrivacyZoneViewModel(
          store: privacy,
          locationService: GeolocatorLocationService(),
        )..load();
      }
      final OfflineMapStore? store = OfflineServices.map;
      if (store != null) {
        _offline = OfflineViewModel(
          mapService: MapService(apiClient: auth.apiClient, offline: store),
          store: store,
        )..load();
      }
      // Het bewaarde profiel kan oud zijn: stil bijwerken.
      unawaited(auth.refreshProfileQuietly());
    }
  }

  @override
  void dispose() {
    _empire?.dispose();
    _offline?.dispose();
    _badges?.dispose();
    _privacy?.dispose();
    super.dispose();
  }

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
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    ProfileHeaderWidget(player: player),
                    const SizedBox(height: AppSpacing.lg),
                    if (player.shield != null) ...[
                      ShieldCardWidget(shield: player.shield!),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    ListenableBuilder(
                      listenable: _empire!,
                      builder: (context, _) => EmpireSharesWidget(
                        shares: _empire!.sharesFor(player.empireByMunicipality),
                        isLoading: _empire!.isLoading,
                        errorMessage: _empire!.errorMessage,
                        onRetry: _empire!.load,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    BadgesCardWidget(viewModel: _badges!),
                    const SizedBox(height: AppSpacing.lg),
                    if (_privacy != null) ...[
                      PrivacyZoneCardWidget(viewModel: _privacy!),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (_offline != null) ...[
                      OfflineCardWidget(viewModel: _offline!),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    ProfileActionsWidget(
                      onHelp: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HelpPage(),
                        ),
                      ),
                      onEdit: () => _openEdit(player),
                      onLogout: _logout,
                      onDelete: _deleteAccount,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    BackendStatusWidget(statusService: widget.statusService),
                    const SizedBox(height: AppSpacing.sm),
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
