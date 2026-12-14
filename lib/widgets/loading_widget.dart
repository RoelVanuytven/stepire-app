import 'package:flutter/material.dart';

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
          const SizedBox(height: 12),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
