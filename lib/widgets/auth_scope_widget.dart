import 'package:flutter/widgets.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';

/// Geeft het [AuthViewModel] door aan alle schermen eronder, zonder het via
/// elke constructor te moeten meegeven (en zonder state-pakket).
///
/// Een scherm vraagt het op met `AuthScopeWidget.of(context)` en wordt
/// automatisch opnieuw getekend als de inlogtoestand of het profiel wijzigt.
class AuthScopeWidget extends InheritedNotifier<AuthViewModel> {
  const AuthScopeWidget({
    super.key,
    required AuthViewModel viewModel,
    required super.child,
  }) : super(notifier: viewModel);

  /// Het viewmodel; het scherm luistert mee naar wijzigingen.
  static AuthViewModel of(BuildContext context) {
    final AuthScopeWidget? scope = context
        .dependOnInheritedWidgetOfExactType<AuthScopeWidget>();
    assert(scope != null, 'Geen AuthScopeWidget boven dit scherm gevonden');
    return scope!.notifier!;
  }

  /// Het viewmodel zonder mee te luisteren: voor in een `onPressed`.
  static AuthViewModel read(BuildContext context) {
    final AuthScopeWidget? scope = context
        .getInheritedWidgetOfExactType<AuthScopeWidget>();
    assert(scope != null, 'Geen AuthScopeWidget boven dit scherm gevonden');
    return scope!.notifier!;
  }
}
