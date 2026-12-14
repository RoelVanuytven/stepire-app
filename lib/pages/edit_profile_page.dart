import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/validators.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/widgets/app_text_field_widget.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/color_picker_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Scherm Profiel aanpassen: spelersnaam en kleur wijzigen. Enkel wat echt
/// veranderd is, gaat naar de backend.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.player});

  /// Het profiel zoals het nu is; vult het formulier vooraf in.
  final Player player;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late Color _selectedColor;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.player.playerName);
    _selectedColor = AppColors.fromHex(widget.player.color);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final String newName = _nameController.text.trim();
    final String newColor = AppColors.toHex(_selectedColor);
    final bool isNameChanged = newName != widget.player.playerName;
    final bool isColorChanged = newColor != widget.player.color.toUpperCase();
    final NavigatorState navigator = Navigator.of(context);
    if (!isNameChanged && !isColorChanged) {
      navigator.pop();
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await AuthScopeWidget.read(context).updateProfile(
        playerName: isNameChanged ? newName : null,
        color: isColorChanged ? newColor : null,
      );
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(content: Text('Profiel bewaard')));
      navigator.pop();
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
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profiel aanpassen')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextFieldWidget(
                  controller: _nameController,
                  label: 'Spelersnaam',
                  icon: Icons.person_outline,
                  maxLength: 20,
                  textInputAction: TextInputAction.done,
                  validator: Validators.playerName,
                  enabled: !_isSubmitting,
                ),
                const SizedBox(height: 24),
                Text('Jouw kleur op de kaart', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                ColorPickerWidget(
                  selectedColor: _selectedColor,
                  enabled: !_isSubmitting,
                  onChanged: (color) {
                    setState(() {
                      _selectedColor = color;
                    });
                  },
                ),
                const SizedBox(height: 32),
                PrimaryButtonWidget(
                  label: 'Bewaren',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
