import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/services/app_update_service.dart';
import 'package:stepire_app/viewmodels/app_update_view_model.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/auth_gate_widget.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/update_gate_widget.dart';

/// De root-widget: stelt het thema in, maakt het [AuthViewModel] aan en laat
/// de [AuthGateWidget] beslissen welk scherm getoond wordt. Daarvoor staat de
/// [UpdateGateWidget]: is er een nieuwe versie, dan komt eerst die.
class StepireApp extends StatefulWidget {
  const StepireApp({super.key, this.authViewModel, this.updateViewModel});

  /// In tests geef je hier een viewmodel met een nagemaakte backend mee.
  final AuthViewModel? authViewModel;

  /// In tests een updatecheck met een nagemaakte `version.json`.
  final AppUpdateViewModel? updateViewModel;

  @override
  State<StepireApp> createState() => _StepireAppState();
}

class _StepireAppState extends State<StepireApp> {
  late final AuthViewModel _authViewModel;
  late final AppUpdateViewModel _updateViewModel;

  @override
  void initState() {
    super.initState();
    _authViewModel = widget.authViewModel ?? AuthViewModel.create();
    _updateViewModel =
        widget.updateViewModel ??
        AppUpdateViewModel(service: AppUpdateService());
    // Bij het starten: kijken of er nog een token van de vorige keer is.
    _authViewModel.restoreSession();
  }

  @override
  void dispose() {
    _authViewModel.dispose();
    _updateViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScopeWidget(
      viewModel: _authViewModel,
      child: MaterialApp(
        title: 'Stepire',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: UpdateGateWidget(
          viewModel: _updateViewModel,
          child: const AuthGateWidget(),
        ),
      ),
    );
  }
}
