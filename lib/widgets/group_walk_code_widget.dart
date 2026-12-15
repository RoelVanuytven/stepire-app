import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/group_walk.dart';

/// QR-code en code van een groepswandeling: anderen scannen de QR-code of
/// typen de code bij "Ik wandel mee".
class GroupWalkCodeWidget extends StatelessWidget {
  const GroupWalkCodeWidget({super.key, required this.walk});

  /// Grootte van de QR-code.
  static const double qrSize = AppSpacing.xxl * 6;

  /// De groepswandeling.
  final GroupWalk walk;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(
              'Laat anderen deze code scannen',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              label: 'QR-code om mee te wandelen',
              child: QrImageView(
                data: walk.joinLink,
                size: qrSize,
                backgroundColor: colors.surface,
                eyeStyle: QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: colors.onSurface,
                ),
                dataModuleStyle: QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: colors.onSurface,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'of typen bij "Ik wandel mee":',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            SelectableText(
              walk.code,
              style: theme.textTheme.headlineMedium?.copyWith(
                letterSpacing: AppSpacing.xs,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
