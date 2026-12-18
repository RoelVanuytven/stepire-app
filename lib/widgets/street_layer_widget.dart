import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:stepire_app/config/app_colors.dart';
import 'package:stepire_app/config/map_config.dart';
import 'package:stepire_app/models/street.dart';

/// Tekent de straten op de spelkaart: elke straat als lijnen in de kleur van
/// haar eigenaar. Een straat zonder eigenaar is dun en grijs; een veroverde
/// straat is dikker en gekleurd, zodat kleur niet het enige verschil is.
///
/// Een tik op een straat geeft die straat door aan [onStreetTap]. Zonder
/// [onStreetTap] (bv. onder het spoor van een wandeling) reageert de laag niet.
///
/// Met [showOwners] `false` zijn alle straten dun en grijs, zonder kleuren
/// van eigenaars: een rustige achtergrond voor je eigen route.
///
/// Je eigen straten ([myName] is de eigenaar) zijn het dikst en krijgen een
/// donkere rand: zo herken je ze ook zonder op de kleur te letten.
class StreetLayerWidget extends StatefulWidget {
  const StreetLayerWidget({
    super.key,
    required this.streets,
    this.onStreetTap,
    this.showOwners = true,
    this.myName,
  });

  /// De straten om te tekenen.
  final List<Street> streets;

  /// Wat er gebeurt als de speler op een straat tikt.
  final ValueChanged<Street>? onStreetTap;

  /// `false`: alle straten grijs (bij een bewaarde wandeling).
  final bool showOwners;

  /// Naam van de ingelogde speler: zijn straten springen eruit. Null = geen
  /// onderscheid.
  final String? myName;

  @override
  State<StreetLayerWidget> createState() => _StreetLayerWidgetState();
}

class _StreetLayerWidgetState extends State<StreetLayerWidget> {
  /// flutter_map zet hier de straat in waarop getikt werd.
  final LayerHitNotifier<Street> _hitNotifier = ValueNotifier(null);

  @override
  void dispose() {
    _hitNotifier.dispose();
    super.dispose();
  }

  void _onTap() {
    final LayerHitResult<Street>? hit = _hitNotifier.value;
    if (hit != null && hit.hitValues.isNotEmpty) {
      widget.onStreetTap?.call(hit.hitValues.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color freeColor = colors.outline;
    final Color borderColor = colors.surface;

    final bool owners = widget.showOwners;
    final String? me = widget.myName;
    bool isMine(Street street) =>
        owners && me != null && street.ownerName == me;

    // Eigen straten als laatste: ze liggen dan boven de andere.
    final List<Street> ordered = [
      for (final Street street in widget.streets)
        if (!isMine(street)) street,
      for (final Street street in widget.streets)
        if (isMine(street)) street,
    ];
    final List<Polyline<Street>> polylines = [
      for (final Street street in ordered)
        for (final line in street.lines)
          Polyline<Street>(
            points: line,
            hitValue: street,
            color: !owners || street.ownerColor == null
                ? freeColor
                : AppColors.fromHex(street.ownerColor!),
            strokeWidth: isMine(street)
                ? MapConfig.myStreetWidth
                : owners && street.hasOwner
                ? MapConfig.ownedStreetWidth
                : MapConfig.freeStreetWidth,
            // Een gouden straat krijgt een brede rand in de accentkleur; je
            // eigen straat een donkere rand.
            borderColor: owners && street.isGolden
                ? colors.secondary
                : isMine(street)
                ? colors.onSurface
                : borderColor,
            borderStrokeWidth: owners && street.isGolden
                ? MapConfig.streetBorderWidth * 3
                : MapConfig.streetBorderWidth,
          ),
    ];
    if (widget.onStreetTap == null) {
      return PolylineLayer<Street>(polylines: polylines);
    }
    return GestureDetector(
      behavior: HitTestBehavior.deferToChild,
      onTap: _onTap,
      child: PolylineLayer<Street>(
        hitNotifier: _hitNotifier,
        polylines: polylines,
      ),
    );
  }
}
