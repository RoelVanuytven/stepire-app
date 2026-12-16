import 'package:flutter/material.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/pages/edit_walk_page.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/share_service.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/walk_detail_view_model.dart';
import 'package:stepire_app/viewmodels/walk_streets_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/confirm_dialog_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/walk_details_widget.dart';

/// Scherm met één wandeling, met knoppen om ze aan te passen of te
/// verwijderen.
class WalkDetailPage extends StatefulWidget {
  const WalkDetailPage({
    super.key,
    required this.walkId,
    required this.walkService,
    this.mapService,
  });

  /// De wandeling.
  final String walkId;

  /// Om de wandeling op te halen, aan te passen en te verwijderen.
  final WalkService walkService;

  /// Voor de straten onder het spoor. Zonder: enkel het spoor.
  final MapService? mapService;

  @override
  State<WalkDetailPage> createState() => _WalkDetailPageState();
}

class _WalkDetailPageState extends State<WalkDetailPage> {
  late final WalkDetailViewModel _viewModel = WalkDetailViewModel(
    walkService: widget.walkService,
    streets: widget.mapService == null
        ? null
        : WalkStreetsViewModel(mapService: widget.mapService!),
    walkId: widget.walkId,
  )..load();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _edit(Walk walk) async {
    final Walk? updated = await Navigator.of(context).push<Walk>(
      MaterialPageRoute(
        builder: (_) =>
            EditWalkPage(walk: walk, walkService: widget.walkService),
      ),
    );
    if (updated != null) {
      // Het antwoord van PUT heeft het spoor; we houden het gewoon.
      _viewModel.replace(updated);
    }
  }

  Future<void> _delete() async {
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool confirmed = await ConfirmDialogWidget.show(
      context,
      title: 'Wandeling verwijderen?',
      message:
          'De wandeling verdwijnt uit je lijst. Je punten en straten blijven.',
      confirmLabel: 'Verwijderen',
      isDestructive: true,
    );
    if (!confirmed) return;
    try {
      await _viewModel.delete();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Wandeling verwijderd')),
      );
      navigator.pop(true);
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final Walk? walk = _viewModel.walk;
        return Scaffold(
          appBar: AppBar(
            title: Text(walk?.name ?? 'Wandeling'),
            actions: [
              if (walk != null) ...[
                IconButton(
                  tooltip: 'Delen',
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => ShareService().shareWalk(walk),
                ),
                IconButton(
                  tooltip: 'Aanpassen',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _edit(walk),
                ),
                IconButton(
                  tooltip: 'Verwijderen',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _delete,
                ),
              ],
            ],
          ),
          body: SafeArea(child: _body(walk)),
        );
      },
    );
  }

  Widget _body(Walk? walk) {
    if (_viewModel.isLoading) {
      return const LoadingWidget(label: 'Wandeling laden…');
    }
    if (walk == null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Wandeling niet geladen',
        message: _viewModel.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: _viewModel.load,
        isError: true,
      );
    }
    // Je route in jouw kleur (de wandelingen hier zijn altijd de jouwe).
    final String? color = AuthScopeWidget.of(context).player?.color;
    final WalkStreetsViewModel? streets = _viewModel.streets;
    if (streets == null) {
      return WalkDetailsWidget(walk: walk, routeColorHex: color);
    }
    return ListenableBuilder(
      listenable: streets,
      builder: (context, _) => WalkDetailsWidget(
        walk: walk,
        streets: streets.streets,
        isLoadingStreets: streets.isLoading,
        hasStreetsError: streets.hasError && !streets.isLoading,
        onRetryStreets: streets.retry,
        routeColorHex: color,
      ),
    );
  }
}
