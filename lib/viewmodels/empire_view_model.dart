// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/empire_share.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/municipality_empire.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';

/// Je rijk per gemeente voor het profiel: welk deel van elke gemeente je
/// bezit. Haalt de gemeenten (met hun totale lengte) één keer op; jouw
/// meters komen uit je profiel.
class EmpireViewModel extends ChangeNotifier {
  EmpireViewModel({required MapService mapService}) : _mapService = mapService;

  final MapService _mapService;
  List<Municipality> _municipalities = const [];
  bool _isDisposed = false;

  /// `true` zolang de gemeenten geladen worden.
  bool isLoading = false;

  /// Foutmelding als laden mislukte, anders null.
  String? errorMessage;

  /// Haalt de gemeenten op.
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      _municipalities = await _mapService.fetchMunicipalities();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Je deel per gemeente, grootste eerst; enkel gemeenten waar je iets
  /// bezit.
  List<EmpireShare> sharesFor(List<MunicipalityEmpire> empire) {
    final Map<String, Municipality> byId = {
      for (final Municipality municipality in _municipalities)
        municipality.municipalityId: municipality,
    };
    final List<EmpireShare> shares = [
      for (final MunicipalityEmpire item in empire)
        if (item.empireMeters > 0)
          EmpireShare(
            name: byId[item.municipalityId]?.name ?? item.municipalityId,
            empireMeters: item.empireMeters,
            totalLengthMeters:
                byId[item.municipalityId]?.totalLengthMeters ?? 0,
          ),
    ];
    shares.sort((a, b) => b.fraction.compareTo(a.fraction));
    return shares;
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
