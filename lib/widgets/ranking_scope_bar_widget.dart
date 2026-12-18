import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/ranking_type.dart';

/// Eén rij boven de ranking: links de knop met het gekozen gebied (opent het
/// keuzepaneel), rechts de schakelaar Rijk / Punten.
class RankingScopeBarWidget extends StatelessWidget {
  const RankingScopeBarWidget({
    super.key,
    required this.areaName,
    required this.level,
    required this.type,
    required this.onPickArea,
    required this.onTypeChanged,
  });

  /// Naam van het gekozen gebied, bv. `Balen`.
  final String areaName;

  /// Het gekozen niveau (staat klein onder de naam).
  final RankingLevel level;

  /// Rijk of punten.
  final RankingType type;

  /// Opent het paneel om een gebied te kiezen.
  final VoidCallback onPickArea;

  /// Rijk of punten gekozen.
  final ValueChanged<RankingType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: 'Gebied: $areaName, ${level.label}. Tik om te wijzigen',
            excludeSemantics: true,
            child: Material(
              color: colors.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.md),
                side: BorderSide(color: colors.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPickArea,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.minTapTarget + AppSpacing.sm,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.place_outlined, color: colors.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                areaName,
                                style: theme.textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                level.label,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.expand_more),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        SegmentedButton<RankingType>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: RankingType.empire, label: Text('Rijk')),
            ButtonSegment(value: RankingType.points, label: Text('Punten')),
          ],
          selected: {type},
          onSelectionChanged: (choice) => onTypeChanged(choice.first),
        ),
      ],
    );
  }
}
