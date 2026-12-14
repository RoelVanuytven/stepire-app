import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// De hoofdknop van een formulier. Tijdens het versturen ([isLoading]) is de
/// knop uitgeschakeld en toont hij een laadindicator, zodat de speler niet
/// twee keer kan tikken.
class PrimaryButtonWidget extends StatelessWidget {
  const PrimaryButtonWidget({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  /// Tekst op de knop.
  final String label;

  /// Wat er gebeurt bij een tik. Met `null` is de knop uitgeschakeld.
  final VoidCallback? onPressed;

  /// `true` terwijl het formulier verstuurd wordt.
  final bool isLoading;

  /// Optioneel icoon voor de tekst.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Widget content = isLoading
        ? const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 3),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(label),
            ],
          );

    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: Semantics(
        label: isLoading ? '$label, bezig' : null,
        child: content,
      ),
    );
  }
}
