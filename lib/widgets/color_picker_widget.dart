import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Laat de speler zijn kleur kiezen uit de vaste spelerskleuren. De gekozen
/// kleur krijgt een vinkje en een rand, dus niet enkel kleur toont de keuze.
class ColorPickerWidget extends StatelessWidget {
  const ColorPickerWidget({
    super.key,
    required this.selectedColor,
    required this.onChanged,
    this.enabled = true,
  });

  /// De kleur die nu gekozen is.
  final Color selectedColor;

  /// Wordt aangeroepen met de nieuwe kleur.
  final ValueChanged<Color> onChanged;

  /// `false` tijdens het bewaren.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final Color color in AppColors.playerColors)
          _ColorDot(
            color: color,
            isSelected: color.toARGB32() == selectedColor.toARGB32(),
            borderColor: colors.onSurface,
            onTap: enabled ? () => onChanged(color) : null,
          ),
      ],
    );
  }
}

/// Eén kiesbaar bolletje van 48 x 48 (groot genoeg om op te tikken).
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.isSelected,
    required this.borderColor,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Kleur ${AppColors.toHex(color)}',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: AppSpacing.minTapTarget,
          height: AppSpacing.minTapTarget,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? borderColor : Colors.transparent,
              width: 3,
            ),
          ),
          child: isSelected
              ? const Icon(Icons.check, color: Colors.white)
              : null,
        ),
      ),
    );
  }
}
