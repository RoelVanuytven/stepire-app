import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/widgets/app_text_field_widget.dart';
import 'package:stepire_app/widgets/form_page_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Scherm Wandeling aanpassen: naam en notitie. Geeft de aangepaste
/// wandeling terug aan het vorige scherm.
class EditWalkPage extends StatefulWidget {
  const EditWalkPage({
    super.key,
    required this.walk,
    required this.walkService,
  });

  /// De wandeling zoals ze nu is.
  final Walk walk;

  /// Om de wijziging te bewaren.
  final WalkService walkService;

  @override
  State<EditWalkPage> createState() => _EditWalkPageState();
}

class _EditWalkPageState extends State<EditWalkPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.walk.name,
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.walk.note ?? '',
  );
  bool _isSubmitting = false;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  static String? _validateName(String? value) {
    final String name = value?.trim() ?? '';
    if (name.isEmpty) return 'Geef de wandeling een naam';
    if (name.length > 60) return 'Hoogstens 60 tekens';
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _isSubmitting = true);
    try {
      final Walk updated = await widget.walkService.updateWalk(
        widget.walk.walkId,
        name: _name.text,
        note: _note.text.trim().isEmpty ? null : _note.text,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Wandeling bewaard')),
      );
      navigator.pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: 'Wandeling aanpassen',
      centerVertically: false,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextFieldWidget(
                controller: _name,
                label: 'Naam',
                icon: Icons.edit_outlined,
                maxLength: 60,
                validator: _validateName,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextFieldWidget(
                controller: _note,
                label: 'Notitie (niet verplicht)',
                icon: Icons.notes,
                maxLength: 500,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButtonWidget(
                label: 'Bewaren',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
