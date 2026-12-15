import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/widgets/player_avatar_widget.dart';
import 'package:stepire_app/widgets/stat_widget.dart';

/// Wat de speler ziet na een tik op een straat: de naam, de deelgemeente, de
/// lengte, wie de eigenaar is en een knop naar de ranking van de straat. Toon
/// het met [StreetInfoWidget.show].
class StreetInfoWidget extends StatelessWidget {
  const StreetInfoWidget({
    super.key,
    required this.street,
    required this.districtName,
    this.onShowRanking,
  });

  /// De straat.
  final Street street;

  /// Naam van de deelgemeente, of `null` als we die niet kennen.
  final String? districtName;

  /// Opent de ranking van de straat; `null` = geen knop.
  final VoidCallback? onShowRanking;

  /// Toont de straat in een paneel onderaan het scherm.
  static Future<void> show(
    BuildContext context, {
    required Street street,
    String? districtName,
    VoidCallback? onShowRanking,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StreetInfoWidget(
        street: street,
        districtName: districtName,
        onShowRanking: onShowRanking == null
            ? null
            : () {
                Navigator.of(sheetContext).pop();
                onShowRanking();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? ownerName = street.ownerName;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(street.name, style: theme.textTheme.titleLarge),
            if (districtName != null)
              Text(districtName!, style: theme.textTheme.bodyMedium),
            if (street.isGolden) ...[
              const SizedBox(height: AppSpacing.sm),
              Chip(
                avatar: Icon(Icons.star, color: theme.colorScheme.secondary),
                label: const Text('Gouden straat vandaag: x3 punten'),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: StatWidget(
                    icon: Icons.straighten,
                    value: '${street.lengthMeters} m',
                    label: 'lengte',
                  ),
                ),
                Expanded(
                  child: ownerName == null
                      ? const StatWidget(
                          icon: Icons.flag_outlined,
                          value: 'Vrij',
                          label: 'nog van niemand',
                        )
                      : Row(
                          children: [
                            PlayerAvatarWidget(
                              playerName: ownerName,
                              colorHex: street.ownerColor ?? '',
                              radius: AppSpacing.lg,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                ownerName,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
            if (onShowRanking != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: onShowRanking,
                icon: const Icon(Icons.emoji_events_outlined),
                label: const Text('Ranking van deze straat'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
