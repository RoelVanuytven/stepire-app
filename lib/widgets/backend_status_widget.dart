import 'package:flutter/material.dart';
import 'package:stepire_app/models/service_status.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/status_service.dart';

/// Kaart die toont of de backend bereikbaar is. Handelt de drie toestanden af:
/// laden, fout (met knop om opnieuw te proberen) en gelukt.
class BackendStatusWidget extends StatefulWidget {
  const BackendStatusWidget({super.key, this.statusService});

  /// Service die de status ophaalt. In tests geef je hier een nagemaakte mee.
  final StatusService? statusService;

  @override
  State<BackendStatusWidget> createState() => _BackendStatusWidgetState();
}

class _BackendStatusWidgetState extends State<BackendStatusWidget> {
  late final StatusService _statusService;
  ServiceStatus? _status;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _statusService = widget.statusService ?? StatusService();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final ServiceStatus status = await _statusService.fetchAuthStatus();
      if (!mounted) return;
      setState(() {
        _status = status;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (_isLoading) {
      return const Card(
        child: ListTile(
          leading: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          title: Text('Verbinding met de server testen…'),
        ),
      );
    }

    if (_errorMessage != null) {
      return Card(
        child: ListTile(
          leading: Icon(Icons.cloud_off, color: colors.error),
          title: const Text('Server niet bereikbaar'),
          subtitle: Text(_errorMessage!),
          trailing: IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Opnieuw proberen',
            onPressed: _loadStatus,
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: Icon(Icons.cloud_done, color: colors.primary),
        title: const Text('Verbonden met de server'),
        subtitle: Text('${_status!.service} · versie ${_status!.version}'),
      ),
    );
  }
}
