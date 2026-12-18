import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/district.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/viewmodels/rankings_view_model.dart';

/// Paneel onderaan om het gebied van de ranking te kiezen: eerst het niveau,
/// dan (waar nodig) de gemeente en de deelgemeente. Elke keuze laadt de
/// ranking meteen; *Klaar* sluit het paneel.
class RankingAreaSheetWidget extends StatefulWidget {
  const RankingAreaSheetWidget({super.key, required this.viewModel});

  /// De ranking waarvoor we kiezen.
  final RankingsViewModel viewModel;

  /// Toont het paneel.
  static Future<void> show(BuildContext context, RankingsViewModel viewModel) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RankingAreaSheetWidget(viewModel: viewModel),
    );
  }

  @override
  State<RankingAreaSheetWidget> createState() => _RankingAreaSheetWidgetState();
}

class _RankingAreaSheetWidgetState extends State<RankingAreaSheetWidget> {
  String _filter = '';

  /// Uitleg per niveau, zodat de keuze geen raadsel is.
  static String _hint(RankingLevel level) => switch (level) {
    RankingLevel.street => 'Eén straat: tik op de kaart op een straat',
    RankingLevel.district => 'Nummer 1 is Baron',
    RankingLevel.municipality => 'Nummer 1 is Burgemeester',
    RankingLevel.province => 'Nummer 1 is Gouverneur',
    RankingLevel.country => 'Nummer 1 is Koning',
  };

  @override
  Widget build(BuildContext context) {
    final RankingsViewModel vm = widget.viewModel;
    final ThemeData theme = Theme.of(context);
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        final bool needsMunicipality =
            vm.level == RankingLevel.district ||
            vm.level == RankingLevel.municipality ||
            vm.level == RankingLevel.province;
        final String needle = _filter.trim().toLowerCase();
        final List<Municipality> matches = [
          for (final Municipality m in vm.municipalities)
            if (needle.isEmpty || m.name.toLowerCase().contains(needle)) m,
        ];
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Welke ranking?', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final RankingLevel option in RankingLevel.values)
                      if (option != RankingLevel.street || vm.street != null)
                        ChoiceChip(
                          label: Text(option.label),
                          selected: option == vm.level,
                          onSelected: (_) => vm.changeLevel(option),
                        ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  vm.level == RankingLevel.street
                      ? vm.areaName
                      : _hint(vm.level),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (needsMunicipality) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Gemeente zoeken',
                      prefixIcon: const Icon(Icons.search),
                      helperText: 'Gekozen: ${vm.municipality?.name ?? '-'}',
                    ),
                    textInputAction: TextInputAction.search,
                    onChanged: (text) => setState(() => _filter = text),
                  ),
                  if (needle.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: matches.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Text(
                                'Geen gemeente met "$_filter" gevonden.',
                              ),
                            )
                          : ListView(
                              shrinkWrap: true,
                              children: [
                                for (final Municipality m in matches.take(8))
                                  ListTile(
                                    title: Text(m.name),
                                    selected:
                                        m.municipalityId ==
                                        vm.municipality?.municipalityId,
                                    onTap: () {
                                      FocusScope.of(context).unfocus();
                                      setState(() => _filter = '');
                                      vm.selectMunicipality(m);
                                    },
                                  ),
                              ],
                            ),
                    ),
                ],
                if (vm.level == RankingLevel.district &&
                    vm.districts.length > 1) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text('Deelgemeente', style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final District d in vm.districts)
                        ChoiceChip(
                          label: Text(d.name),
                          selected: d.districtId == vm.district?.districtId,
                          onSelected: (_) => vm.selectDistrict(d),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Klaar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
