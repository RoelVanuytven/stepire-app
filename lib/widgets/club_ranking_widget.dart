import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/viewmodels/club_ranking_view_model.dart';
import 'package:stepire_app/widgets/club_ranking_tile_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';

/// Tab "Verenigingen": keuze maandscore of kaartstand en de lijst, met de
/// vier toestanden laden, fout, leeg en gevuld.
class ClubRankingWidget extends StatelessWidget {
  const ClubRankingWidget({super.key, required this.viewModel});

  /// De ranking van de verenigingen.
  final ClubRankingViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Maandscore')),
                ButtonSegment(value: true, label: Text('Kaartstand')),
              ],
              selected: {viewModel.byEmpire},
              onSelectionChanged: (value) =>
                  viewModel.sortByEmpire(value.first),
            ),
          ),
          Expanded(child: _list()),
        ],
      ),
    );
  }

  Widget _list() {
    if (viewModel.isLoading && viewModel.entries.isEmpty) {
      return const LoadingWidget(label: 'Verenigingen laden…');
    }
    if (viewModel.errorMessage != null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Ranking niet geladen',
        message: viewModel.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: viewModel.load,
        isError: true,
      );
    }
    if (viewModel.entries.isEmpty) {
      return const MessageWidget(
        icon: Icons.groups_outlined,
        title: 'Nog geen verenigingen',
        message: 'Maak een groep bij Groepen en wandel samen.',
      );
    }
    return RefreshIndicator(
      onRefresh: viewModel.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        itemCount: viewModel.entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) => ClubRankingTileWidget(
          entry: viewModel.entries[index],
          byEmpire: viewModel.byEmpire,
        ),
      ),
    );
  }
}
