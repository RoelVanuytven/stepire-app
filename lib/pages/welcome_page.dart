import 'package:flutter/material.dart';
import 'package:stepire_app/pages/login_page.dart';
import 'package:stepire_app/pages/register_page.dart';

/// Welkomscherm: het eerste wat je ziet als je niet ingelogd bent. Van hier
/// ga je naar registreren of inloggen.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Welkom')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset(
                    'assets/logo/stepire-wordmark.png',
                    height: 96,
                    semanticLabel: 'Stepire',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Wandel. Verover. Regeer.',
                    style: textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Elke straat waar je door wandelt levert punten op. Wie de '
                    'meeste punten heeft, kleurt de straat in zijn kleur.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => _open(context, const RegisterPage()),
                    child: const Text('Account aanmaken'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => _open(context, const LoginPage()),
                    child: const Text('Ik heb al een account'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
