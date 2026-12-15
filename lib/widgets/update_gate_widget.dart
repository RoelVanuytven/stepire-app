import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stepire_app/pages/update_page.dart';
import 'package:stepire_app/viewmodels/app_update_view_model.dart';

/// Zet het scherm "Nieuwe versie" vóór de app zodra er een update is. Kijkt
/// bij het starten en telkens als je naar de app terugkeert.
class UpdateGateWidget extends StatefulWidget {
  const UpdateGateWidget({
    super.key,
    required this.viewModel,
    required this.child,
  });

  /// Het bijwerken.
  final AppUpdateViewModel viewModel;

  /// De app zelf.
  final Widget child;

  @override
  State<UpdateGateWidget> createState() => _UpdateGateWidgetState();
}

class _UpdateGateWidgetState extends State<UpdateGateWidget>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.viewModel.check());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.viewModel.check());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) => widget.viewModel.showUpdate
          ? UpdatePage(viewModel: widget.viewModel)
          : widget.child,
    );
  }
}
