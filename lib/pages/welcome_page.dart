import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/pages/help_page.dart';
import 'package:stepire_app/pages/login_page.dart';
import 'package:stepire_app/pages/register_page.dart';
import 'package:stepire_app/widgets/brand_header_widget.dart';
import 'package:stepire_app/widgets/form_page_widget.dart';

/// Welkomscherm: het eerste wat je ziet als je niet ingelogd bent. Van hier
/// ga je naar registreren of inloggen.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: 'Welkom',
      children: [
        const BrandHeaderWidget(),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Elke straat waar je door wandelt levert punten op. Wie de '
          'meeste punten heeft, kleurt de straat in zijn kleur.',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xxl),
        FilledButton(
          onPressed: () => _open(context, const RegisterPage()),
          child: const Text('Account aanmaken'),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: () => _open(context, const LoginPage()),
          child: const Text('Ik heb al een account'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton.icon(
          onPressed: () => _open(context, const HelpPage()),
          icon: const Icon(Icons.help_outline),
          label: const Text('Hoe werkt Stepire?'),
        ),
      ],
    );
  }
}
