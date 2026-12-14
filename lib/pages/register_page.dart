import 'package:flutter/material.dart';
import 'package:stepire_app/config/validators.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/widgets/app_text_field_widget.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Scherm Account aanmaken. Vraagt spelersnaam, e-mailadres, wachtwoord en
/// of je 13 of ouder bent. Ben je jonger, dan is het e-mailadres van een
/// ouder verplicht. Na het aanmaken ben je meteen ingelogd.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _repeatController = TextEditingController();
  final TextEditingController _parentEmailController = TextEditingController();
  bool _isThirteenOrOlder = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    _parentEmailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
    });
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    try {
      await AuthScopeWidget.read(context).register(
        playerName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        isThirteenOrOlder: _isThirteenOrOlder,
        parentEmail: _isThirteenOrOlder
            ? null
            : _parentEmailController.text.trim(),
      );
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Welkom bij Stepire!')),
      );
      // Ingelogd: de AuthGate toont nu de app; dit scherm mag weg.
      setState(() {
        _isSubmitting = false;
      });
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account aanmaken')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppTextFieldWidget(
                        controller: _nameController,
                        label: 'Spelersnaam',
                        icon: Icons.person_outline,
                        helperText: 'Andere spelers zien deze naam',
                        maxLength: 20,
                        autofillHints: const [AutofillHints.newUsername],
                        validator: Validators.playerName,
                        enabled: !_isSubmitting,
                      ),
                      const SizedBox(height: 16),
                      AppTextFieldWidget(
                        controller: _emailController,
                        label: 'E-mailadres',
                        icon: Icons.mail_outline,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: Validators.email,
                        enabled: !_isSubmitting,
                      ),
                      const SizedBox(height: 16),
                      AppTextFieldWidget(
                        controller: _passwordController,
                        label: 'Wachtwoord',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        helperText: 'Minstens 8 tekens',
                        autofillHints: const [AutofillHints.newPassword],
                        validator: Validators.newPassword,
                        enabled: !_isSubmitting,
                      ),
                      const SizedBox(height: 16),
                      AppTextFieldWidget(
                        controller: _repeatController,
                        label: 'Wachtwoord herhalen',
                        icon: Icons.lock_outline,
                        isPassword: true,
                        validator: (value) => Validators.repeatPassword(
                          value,
                          _passwordController.text,
                        ),
                        enabled: !_isSubmitting,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Ik ben 13 jaar of ouder'),
                        value: _isThirteenOrOlder,
                        onChanged: _isSubmitting
                            ? null
                            : (value) {
                                setState(() {
                                  _isThirteenOrOlder = value;
                                });
                              },
                      ),
                      if (!_isThirteenOrOlder) ...[
                        const SizedBox(height: 8),
                        AppTextFieldWidget(
                          controller: _parentEmailController,
                          label: 'E-mailadres van een ouder',
                          icon: Icons.family_restroom,
                          keyboardType: TextInputType.emailAddress,
                          helperText: 'Verplicht als je jonger bent dan 13',
                          validator: Validators.email,
                          enabled: !_isSubmitting,
                        ),
                      ],
                      const SizedBox(height: 24),
                      PrimaryButtonWidget(
                        label: 'Account aanmaken',
                        isLoading: _isSubmitting,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
