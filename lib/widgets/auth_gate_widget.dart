import 'package:flutter/material.dart';
import 'package:stepire_app/pages/home_page.dart';
import 'package:stepire_app/pages/welcome_page.dart';
import 'package:stepire_app/viewmodels/auth_status.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';

/// De poort van de app: beslist welk scherm je ziet op basis van de
/// inlogtoestand.
///
/// - nog niet geweten (app start op): laadscherm
/// - niet ingelogd: welkomscherm
/// - ingelogd: de app zelf ([HomePage])
///
/// Omdat dit widget meeluistert naar het AuthViewModel, wisselt het scherm
/// vanzelf bij in- of uitloggen.
class AuthGateWidget extends StatelessWidget {
  const AuthGateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthStatus status = AuthScopeWidget.of(context).status;

    switch (status) {
      case AuthStatus.unknown:
        return const Scaffold(body: LoadingWidget(label: 'Stepire start…'));
      case AuthStatus.signedOut:
        return const WelcomePage();
      case AuthStatus.signedIn:
        return const HomePage();
    }
  }
}
