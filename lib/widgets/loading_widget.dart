import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';

/// Laadindicator met een korte uitleg, voor terwijl gegevens opgehaald worden.
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key, this.label = 'Laden…'});

  /// Tekst onder de indicator.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.md),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
