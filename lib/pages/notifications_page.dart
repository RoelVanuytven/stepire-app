import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stepire_app/viewmodels/notifications_view_model.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/notification_tile_widget.dart';

/// Scherm Meldingen: wie je straten veroverde, je schild, je schatkist en de
/// 1%-regel. Bij het openen wordt alles als gelezen gemarkeerd.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.viewModel});

  /// Gedeeld met het belletje, zodat dat meteen op 0 springt.
  final NotificationsViewModel viewModel;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    // Na de eerste frame: het viewmodel is gedeeld met het belletje, dat
    // anders tijdens het bouwen van deze pagina zou herbouwen.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_open()));
  }

  Future<void> _open() async {
    await widget.viewModel.load();
    await widget.viewModel.markAllRead();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meldingen')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) => _body(widget.viewModel),
        ),
      ),
    );
  }

  Widget _body(NotificationsViewModel vm) {
    if (vm.isLoading && vm.items.isEmpty) {
      return const LoadingWidget(label: 'Meldingen laden…');
    }
    if (vm.errorMessage != null && vm.items.isEmpty) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Meldingen niet geladen',
        message: vm.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: vm.load,
        isError: true,
      );
    }
    if (vm.items.isEmpty) {
      return const MessageWidget(
        icon: Icons.notifications_none,
        title: 'Nog geen meldingen',
        message:
            'Hier zie je wie je straten verovert, je schild en je '
            'schatkist.',
      );
    }
    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView.separated(
        itemCount: vm.items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) =>
            NotificationTileWidget(notification: vm.items[index]),
      ),
    );
  }
}
