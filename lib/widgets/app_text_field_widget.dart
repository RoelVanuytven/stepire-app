import 'package:flutter/material.dart';

/// Invoerveld in de Stepire-stijl voor formulieren: label, icoon, het juiste
/// toetsenbord en de validatiemelding onder het veld. Voor wachtwoorden
/// ([isPassword]) komt er een oogje om de tekst te tonen of te verbergen.
class AppTextFieldWidget extends StatefulWidget {
  const AppTextFieldWidget({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.isPassword = false,
    this.helperText,
    this.autofillHints,
    this.maxLength,
    this.onSubmitted,
    this.enabled = true,
    this.maxLines = 1,
  });

  /// Houdt de ingetypte tekst bij; het scherm ruimt hem op in `dispose()`.
  final TextEditingController controller;

  /// Tekst boven het veld, bv. 'E-mailadres'.
  final String label;

  /// Icoon vooraan in het veld.
  final IconData? icon;

  /// Geeft `null` als de waarde goed is, anders de foutmelding.
  final FormFieldValidator<String>? validator;

  /// Soort toetsenbord, bv. [TextInputType.emailAddress].
  final TextInputType? keyboardType;

  /// Knop rechtsonder op het toetsenbord: volgende veld of klaar.
  final TextInputAction textInputAction;

  /// Verbergt de tekst en toont het oogje.
  final bool isPassword;

  /// Korte uitleg onder het veld.
  final String? helperText;

  /// Helpt de wachtwoordbeheerder van het toestel het veld te herkennen.
  final Iterable<String>? autofillHints;

  /// Maximaal aantal tekens.
  final int? maxLength;

  /// Wat er gebeurt als de speler op 'klaar' tikt in dit veld.
  final ValueChanged<String>? onSubmitted;

  /// `false` tijdens het versturen, zodat er niets meer kan wijzigen.
  final bool enabled;

  /// Aantal regels; meer dan 1 voor een langere tekst (bv. een notitie).
  final int maxLines;

  @override
  State<AppTextFieldWidget> createState() => _AppTextFieldWidgetState();
}

class _AppTextFieldWidgetState extends State<AppTextFieldWidget> {
  bool _isHidden = true;

  void _toggleVisibility() {
    setState(() {
      _isHidden = !_isHidden;
    });
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: widget.isPassword && _isHidden,
      autocorrect: !widget.isPassword,
      enableSuggestions: !widget.isPassword,
      autofillHints: widget.autofillHints,
      maxLength: widget.maxLength,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      enabled: widget.enabled,
      onFieldSubmitted: widget.onSubmitted,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        counterText: '',
        prefixIcon: widget.icon == null ? null : Icon(widget.icon),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(_isHidden ? Icons.visibility : Icons.visibility_off),
                tooltip: _isHidden
                    ? 'Wachtwoord tonen'
                    : 'Wachtwoord verbergen',
                onPressed: _toggleVisibility,
              )
            : null,
      ),
    );
  }
}
