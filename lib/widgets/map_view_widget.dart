import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/models/radar_image.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/treasure.dart';
import 'package:stepire_app/viewmodels/map_view_model.dart';
import 'package:stepire_app/widgets/birthday_marker_widget.dart';
import 'package:stepire_app/widgets/game_map_widget.dart';
import 'package:stepire_app/widgets/map_coverage_banner_widget.dart';
import 'package:stepire_app/widgets/map_notice_widget.dart';
import 'package:stepire_app/widgets/map_legend_widget.dart';
import 'package:stepire_app/widgets/map_status_widget.dart';
import 'package:stepire_app/widgets/municipality_picker_widget.dart';
import 'package:stepire_app/widgets/recenter_button_widget.dart';
import 'package:stepire_app/widgets/selected_loop_widget.dart';
import 'package:stepire_app/widgets/street_info_widget.dart';
import 'package:stepire_app/widgets/treasure_marker_widget.dart';

/// De geopende kaart met alles wat erbovenop ligt: de laadbalk, de knoppen
/// om naar een gemeente te springen, de knop "naar mijn plaats" en de
/// melding als er hier geen straten liggen.
class MapViewWidget extends StatelessWidget {
  const MapViewWidget({
    super.key,
    required this.viewModel,
    required this.mapController,
    required this.playerColorHex,
    this.playerName,
    this.onShowRanking,
    this.treasure,
    this.loop,
    this.onStartLoop,
    this.onClearLoop,
    this.radar,
    this.onShowStory,
    this.topRight,
  });

  /// De toestand van de kaart.
  final MapViewModel viewModel;

  /// Waarmee we de kaart verplaatsen.
  final MapController mapController;

  /// Kleur van de speler als `#RRGGBB`.
  final String playerColorHex;

  /// Naam van de speler: zijn straten springen eruit (en de legende).
  final String? playerName;

  /// Opent de ranking van een straat (vanuit het paneel van de straat).
  final ValueChanged<Street>? onShowRanking;

  /// De schatkist van vandaag om te tonen, of null.
  final Treasure? treasure;

  /// De gekozen lus, of null.
  final PlannedLoop? loop;

  /// Start een wandeling met de gekozen lus.
  final VoidCallback? onStartLoop;

  /// Haalt de lus van de kaart.
  final VoidCallback? onClearLoop;

  /// Het radarbeeld over de kaart, of null.
  final RadarImage? radar;

  /// Opent het verhaal van een straat (vanuit het paneel van de straat).
  final ValueChanged<Street>? onShowStory;

  /// Knop rechtsboven op de kaart (bv. de radar), of null.
  final Widget? topRight;

  void _goTo(Municipality municipality) {
    // De kaart meldt de verplaatsing zelf aan het viewmodel (onMoved), dat
    // dan de straten rond het nieuwe midden laadt.
    mapController.move(municipality.center, MapConfig.initialZoom);
  }

  void _showTreasure(BuildContext context, Treasure chest) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Schatkist in ${chest.streetName}: wandel er vandaag door voor '
          '+${chest.points} punten.',
        ),
      ),
    );
  }

  void _showStreet(BuildContext context, Street street) {
    StreetInfoWidget.show(
      context,
      street: street,
      districtName: viewModel.districtName(street.districtId),
      onShowRanking: onShowRanking == null
          ? null
          : () => onShowRanking!(street),
      onShowStory: onShowStory == null ? null : () => onShowStory!(street),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showPicker =
        viewModel.municipalities.isNotEmpty &&
        (viewModel.playerPosition == null || viewModel.isEmptyHere);

    return Stack(
      children: [
        GameMapWidget(
          mapController: mapController,
          initialCenter: viewModel.center,
          streets: viewModel.streets,
          playerPosition: viewModel.playerPosition,
          playerColorHex: playerColorHex,
          playerName: playerName,
          onMoved: viewModel.onMapMoved,
          onStreetTap: (street) => _showStreet(context, street),
          routeLine: loop?.line ?? const [],
          overlayTileUrl: radar?.tileUrl,
          markers: [
            for (final Street street in viewModel.streets)
              if (street.birthday != null && street.middle != null)
                Marker(
                  point: street.middle!,
                  width: BirthdayMarkerWidget.size,
                  height: BirthdayMarkerWidget.size,
                  child: BirthdayMarkerWidget(
                    streetName: street.name,
                    onTap: () => _showStreet(context, street),
                  ),
                ),
            if (treasure != null)
              Marker(
                point: treasure!.position,
                width: TreasureMarkerWidget.size,
                height: TreasureMarkerWidget.size,
                child: TreasureMarkerWidget(
                  streetName: treasure!.streetName,
                  onTap: () => _showTreasure(context, treasure!),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MapStatusWidget(
                  isLoading: viewModel.isLoadingStreets,
                  hasError: viewModel.hasLoadError,
                  onRetry: viewModel.retryStreets,
                ),
                if (viewModel.isMapStillLoading && !viewModel.isEmptyHere)
                  const MapCoverageBannerWidget(),
                if (showPicker)
                  MunicipalityPickerWidget(
                    search: viewModel.searchMunicipalities,
                    onSelected: _goTo,
                  ),
              ],
            ),
          ),
        ),
        if (!showPicker && viewModel.streets.isNotEmpty)
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.sm,
            child: MapLegendWidget(playerColorHex: playerColorHex),
          ),
        if (topRight != null)
          Positioned(
            top: AppSpacing.sm,
            right: AppSpacing.sm,
            child: topRight!,
          ),
        if (viewModel.isEmptyHere) Center(child: _emptyNotice()),
        if (loop != null)
          Positioned(
            left: AppSpacing.sm,
            right: AppSpacing.sm,
            bottom: AppSpacing.xxl * 2 + AppSpacing.lg,
            child: SelectedLoopWidget(
              loop: loop!,
              onStart: onStartLoop ?? () {},
              onClear: onClearLoop ?? () {},
            ),
          ),
        if (viewModel.playerPosition != null)
          Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: RecenterButtonWidget(
              onPressed: () => mapController.move(
                viewModel.playerPosition!,
                MapConfig.initialZoom,
              ),
            ),
          ),
      ],
    );
  }

  /// Geen straten hier: ofwel is de server nog aan het inladen, ofwel staat
  /// de speler buiten België.
  Widget _emptyNotice() {
    if (viewModel.isMapStillLoading) {
      return MapNoticeWidget(
        icon: Icons.hourglass_top,
        title: 'De kaart van deze buurt wordt nog ingeladen',
        message:
            'De server haalt de straten hier nu als eerste op. Een wandeling '
            'telt mee: de punten volgen zodra de kaart klaar is.',
        actionLabel: 'Opnieuw proberen',
        onAction: viewModel.retryStreets,
      );
    }
    if (viewModel.municipalities.isEmpty) {
      return MapNoticeWidget(
        icon: Icons.hourglass_empty,
        title: 'De kaart wordt nog klaargezet',
        message:
            'De server laadt de straten nog in. Probeer het over een paar '
            'minuten opnieuw.',
        actionLabel: 'Opnieuw proberen',
        onAction: viewModel.start,
      );
    }
    return const MapNoticeWidget(
      icon: Icons.explore_outlined,
      title: 'Hier liggen geen straten van het spel',
      message:
          'Stepire speelt in heel België. Zoek bovenaan een gemeente om '
          'ernaartoe te gaan.',
    );
  }
}
