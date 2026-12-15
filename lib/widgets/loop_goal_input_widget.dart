import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/loop_goal.dart';

/// Wat de lusplanner zoekt: kiezen tussen afstand en punten, zelf een
/// waarde typen (km mag met een komma) of een snelle keuze aantikken.
class LoopGoalInputWidget extends StatefulWidget {
  const LoopGoalInputWidget({
    super.key,
    required this.goal,
    required this.valueText,
    required this.presets,
    required this.onGoalChanged,
    required this.onSubmitted,
    required this.onPreset,
    this.errorText,
  });

  /// Afstand of punten.
  final LoopGoal goal;

  /// De huidige waarde, zoals ze in het veld hoort (`3,7` of `500`).
  final String valueText;

  /// Snelle keuzes voor dit doel.
  final List<int> presets;

  /// Andere manier van zoeken gekozen.
  final ValueChanged<LoopGoal> onGoalChanged;

  /// De speler drukt op "Zoek lussen" of op Enter.
  final ValueChanged<String> onSubmitted;

  /// Een snelle keuze aangetikt.
  final ValueChanged<int> onPreset;

  /// Waarom de waarde niet kan, of null.
  final String? errorText;

  @override
  State<LoopGoalInputWidget> createState() => _LoopGoalInputWidgetState();
}

class _LoopGoalInputWidgetState extends State<LoopGoalInputWidget> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.valueText,
  );

  @override
  void didUpdateWidget(LoopGoalInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.goal != widget.goal ||
        oldWidget.valueText != widget.valueText) {
      _controller.text = widget.valueText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    widget.onSubmitted(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDistance = widget.goal == LoopGoal.distance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<LoopGoal>(
          segments: const [
            ButtonSegment(
              value: LoopGoal.distance,
              icon: Icon(Icons.straighten),
              label: Text('Afstand'),
            ),
            ButtonSegment(
              value: LoopGoal.points,
              icon: Icon(Icons.emoji_events_outlined),
              label: Text('Punten'),
            ),
          ],
          selected: {widget.goal},
          onSelectionChanged: (value) => widget.onGoalChanged(value.first),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: isDistance,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(isDistance ? r'[0-9.,]' : r'[0-9]'),
                  ),
                ],
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: isDistance ? 'Lengte van de lus' : 'Minstens',
                  helperText: isDistance
                      ? 'Van 0,5 tot 15 km, bv. 3,7'
                      : 'Van 10 tot 3000 punten',
                  suffixText: widget.goal.unit,
                  errorText: widget.errorText,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(
                    AppSpacing.minTapTarget,
                    AppSpacing.minTapTarget,
                  ),
                ),
                onPressed: _submit,
                child: const Text('Zoek lussen'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final int preset in widget.presets)
              ActionChip(
                label: Text('$preset ${widget.goal.unit}'),
                onPressed: () => widget.onPreset(preset),
              ),
          ],
        ),
      ],
    );
  }
}
