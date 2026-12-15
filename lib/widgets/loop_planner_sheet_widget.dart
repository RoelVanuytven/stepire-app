import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/viewmodels/loop_planner_view_model.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/loop_tile_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';

/// Onderblad "Plan een lus": lengte kiezen en een van de 3 beste lussen
/// aantikken. Laden, fout, leeg en gevuld.
class LoopPlannerSheetWidget extends StatelessWidget {
  const LoopPlannerSheetWidget({
    super.key,
    required this.viewModel,
    required this.onSelected,
  });

  /// De lusplanner.
  final LoopPlannerViewModel viewModel;

  /// Een lus is gekozen.
  final ValueChanged<PlannedLoop> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Plan een lus', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<int>(
              segments: [
                for (final int km in LoopPlannerViewModel.lengths)
                  ButtonSegment(value: km, label: Text('$km km')),
              ],
              selected: {viewModel.km},
              onSelectionChanged: (value) =>
                  viewModel.changeLength(value.first),
            ),
            const SizedBox(height: AppSpacing.md),
            _content(),
          ],
        ),
      ),
    );
  }

  Widget _content() {
    if (viewModel.isLoading) {
      return const SizedBox(
        height: AppSpacing.xxl * 4,
        child: LoadingWidget(label: 'Lussen berekenen…'),
      );
    }
    if (viewModel.errorMessage != null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Geen lussen berekend',
        message: viewModel.errorMessage,
        isError: true,
      );
    }
    if (viewModel.loops.isEmpty) {
      return const MessageWidget(
        icon: Icons.route,
        title: 'Geen lus gevonden',
        message: 'Hier liggen te weinig straten van het spel.',
      );
    }
    return Column(
      children: [
        for (final PlannedLoop loop in viewModel.loops)
          LoopTileWidget(loop: loop, onTap: () => onSelected(loop)),
      ],
    );
  }
}
