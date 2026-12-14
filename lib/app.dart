import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_theme.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/widgets/auth_gate_widget.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';

/// De root-widget: stelt het thema in, maakt het [AuthViewModel] aan en laat
/// de [AuthGateWidget] beslissen welk scherm getoond wordt.
class StepireApp extends StatefulWidget {
  const StepireApp({super.key, this.authViewModel});

  /// In tests geef je hier een viewmodel met een nagemaakte backend mee.
  final AuthViewModel? authViewModel;

  @override
  State<StepireApp> createState() => _StepireAppState();
}

class _StepireAppState extends State<StepireApp> {
  late final AuthViewModel _authViewModel;

  @override
  void initState() {
    super.initState();
    _authViewModel = widget.authViewModel ?? AuthViewModel.create();
    // Bij het starten: kijken of er nog een token van de vorige keer is.
    _authViewModel.restoreSession();
  }

  @override
  void dispose() {
    _authViewModel.dispose();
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
        home: const AuthGateWidget(),
      ),
    );
  }
}
