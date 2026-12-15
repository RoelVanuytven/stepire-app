import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/validators.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_service.dart';
import 'package:stepire_app/widgets/app_text_field_widget.dart';
import 'package:stepire_app/widgets/form_page_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Scherm Groep maken of Groep aanpassen: naam en uitleg. Geeft de bewaarde
/// groep terug aan het vorige scherm.
class GroupFormPage extends StatefulWidget {
  const GroupFormPage({super.key, required this.groupService, this.group});

  /// Om de groep te bewaren.
  final GroupService groupService;

  /// De groep om aan te passen, of `null` voor een nieuwe groep.
  final Group? group;

  @override
  State<GroupFormPage> createState() => _GroupFormPageState();
}

class _GroupFormPageState extends State<GroupFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.group?.name ?? '',
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.group?.description ?? '',
  );
  bool _isSubmitting = false;

  bool get _isNew => widget.group == null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _isSubmitting = true);
    try {
      final Group saved = _isNew
          ? await widget.groupService.createGroup(
              name: _name.text,
              description: _description.text,
            )
          : await widget.groupService.updateGroup(
              widget.group!.groupId,
              name: _name.text,
              description: _description.text,
            );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(_isNew ? 'Groep gemaakt' : 'Groep bewaard')),
      );
      navigator.pop(saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: _isNew ? 'Groep maken' : 'Groep aanpassen',
      centerVertically: false,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextFieldWidget(
                controller: _name,
                label: 'Naam van de groep',
                icon: Icons.groups_outlined,
                maxLength: 40,
                validator: Validators.groupName,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextFieldWidget(
                controller: _description,
                label: 'Uitleg (niet verplicht)',
                icon: Icons.notes,
                maxLength: 300,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: Validators.groupDescription,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButtonWidget(
                label: _isNew ? 'Groep maken' : 'Bewaren',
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
