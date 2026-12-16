// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/offline_municipality.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/offline_map_store.dart';
import 'package:stepire_app/viewmodels/municipality_search_view_model.dart';

/// "Download mijn gemeente": welke gemeenten op de gsm staan, een gemeente
/// downloaden of weer wissen.
class OfflineViewModel extends ChangeNotifier {
  OfflineViewModel({
    required MapService mapService,
    required OfflineMapStore store,
  }) : _mapService = mapService,
       _store = store;

  final MapService _mapService;
  final OfflineMapStore _store;
  bool _isDisposed = false;

  /// De gemeenten die je kan downloaden (enkel ingeladen gemeenten).
  List<Municipality> municipalities = const [];

  /// Zoektekst in de kaart Offline (sinds 0.17.0: heel België).
  String query = '';

  /// Wat de kaart toont: zonder zoektekst enkel wat al gedownload is, met
  /// zoektekst de gemeenten die passen (hoogstens 6), gedownloade eerst.
  List<Municipality> get visibleMunicipalities {
    if (query.trim().isEmpty) {
      return municipalities
          .where(
            (municipality) => offlineOf(municipality.municipalityId) != null,
          )
          .toList();
    }
    return MunicipalitySearchViewModel(municipalities).search(query);
  }

  /// Nieuwe zoektekst.
  void search(String text) {
    query = text;
    _notify();
  }

  /// De gedownloade gemeenten.
  List<OfflineMunicipality> downloaded = const [];

  /// De gemeente die nu gedownload wordt, of null.
  String? busyId;

  /// Foutmelding, of null.
  String? errorMessage;

  /// Laadt de gemeenten en wat al op de gsm staat.
  Future<void> load() async {
    downloaded = await _store.downloaded();
    try {
      municipalities = (await _mapService.fetchMunicipalities())
          .where((municipality) => municipality.loaded)
          .toList();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    _notify();
  }

  /// Is [municipalityId] al gedownload?
  OfflineMunicipality? offlineOf(String municipalityId) {
    for (final OfflineMunicipality item in downloaded) {
      if (item.municipalityId == municipalityId) return item;
    }
    return null;
  }

  /// Downloadt alle straten van [municipality].
  Future<void> download(Municipality municipality) async {
    busyId = municipality.municipalityId;
    errorMessage = null;
    _notify();
    try {
      await _mapService.downloadMunicipality(municipality);
      downloaded = await _store.downloaded();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    busyId = null;
    _notify();
  }

  /// Wist [municipalityId] van de gsm.
  Future<void> remove(String municipalityId) async {
    await _store.removeMunicipality(municipalityId);
    downloaded = await _store.downloaded();
    _notify();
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
