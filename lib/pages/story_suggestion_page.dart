import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/validators.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/story_service.dart';
import 'package:stepire_app/widgets/app_text_field_widget.dart';
import 'package:stepire_app/widgets/form_page_widget.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// Scherm Verhaal voorstellen: naar wie of wat is de straat genoemd? Een
/// beheerder keurt het goed; dan krijg je de badge Geschiedschrijver. Geeft
/// `true` terug als het voorstel verstuurd is.
class StorySuggestionPage extends StatefulWidget {
  const StorySuggestionPage({
    super.key,
    required this.storyService,
    required this.streetId,
    required this.streetName,
  });

  /// Om het voorstel te versturen.
  final StoryService storyService;

  /// De straat.
  final String streetId;

  /// Naam van de straat.
  final String streetName;

  @override
  State<StorySuggestionPage> createState() => _StorySuggestionPageState();
}

class _StorySuggestionPageState extends State<StorySuggestionPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _namedAfter = TextEditingController();
  final TextEditingController _wikidata = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _namedAfter.dispose();
    _wikidata.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    setState(() => _isSubmitting = true);
    try {
      await widget.storyService.suggest(
        widget.streetId,
        namedAfter: _namedAfter.text,
        wikidataId: _wikidata.text,
        note: _note.text,
      );
      if (!mounted) return;
      navigator.pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPageWidget(
      title: 'Verhaal voorstellen',
      centerVertically: false,
      children: [
        Text(
          'Naar wie of wat is de ${widget.streetName} genoemd?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.lg),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextFieldWidget(
                controller: _namedAfter,
                label: 'Genoemd naar',
                icon: Icons.person_outline,
                maxLength: 120,
                validator: Validators.namedAfter,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextFieldWidget(
                controller: _wikidata,
                label: 'Wikidata-id (niet verplicht), bv. Q2183476',
                icon: Icons.tag,
                maxLength: 12,
                validator: Validators.wikidataId,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextFieldWidget(
                controller: _note,
                label: 'Uitleg of bron (niet verplicht)',
                icon: Icons.notes,
                maxLength: 500,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: Validators.storyNote,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButtonWidget(
                label: 'Voorstel versturen',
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
