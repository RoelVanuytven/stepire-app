import 'package:flutter/material.dart';
import 'package:stepire_app/services/group_walk_service.dart';

/// Dialoog "Ik wandel mee": typ de code van 6 tekens (of plak de link van de
/// QR-code). Geeft de code terug, of null bij Annuleren.
class JoinGroupWalkDialogWidget extends StatefulWidget {
  const JoinGroupWalkDialogWidget({super.key});

  /// Toont de dialoog.
  static Future<String?> show(BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => const JoinGroupWalkDialogWidget(),
    );
  }

  @override
  State<JoinGroupWalkDialogWidget> createState() =>
      _JoinGroupWalkDialogWidgetState();
}

class _JoinGroupWalkDialogWidgetState extends State<JoinGroupWalkDialogWidget> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String? code = GroupWalkService.codeFrom(_controller.text);
    if (code == null) {
      setState(() => _error = 'Een code heeft 6 letters of cijfers.');
      return;
    }
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ik wandel mee'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: 'Code van de groepswandeling',
          hintText: 'K7Q2MX',
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuleren'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Meedoen')),
      ],
    );
  }
}
