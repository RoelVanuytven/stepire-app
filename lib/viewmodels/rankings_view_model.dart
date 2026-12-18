// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/district.dart';
import 'package:stepire_app/models/municipality.dart';
import 'package:stepire_app/models/ranking_entry.dart';
import 'package:stepire_app/models/ranking_level.dart';
import 'package:stepire_app/models/ranking_type.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/game_service.dart';
import 'package:stepire_app/services/map_service.dart';
import 'package:stepire_app/services/ranking_service.dart';

/// De toestand van het scherm Rankings: welk niveau en gebied, rijk of punten,
/// de zoektekst en de lijst (laden, fout, leeg of gevuld).
///
/// Eerst laden we de gemeenten met hun deelgemeenten (om te kiezen), daarna
/// de ranking. Zoeken gebeurt in de backend (`?q=`), 300 ms na de laatste
/// letter.
class RankingsViewModel extends ChangeNotifier {
  RankingsViewModel({
    required RankingService rankingService,
    required MapService mapService,
    Street? street,
    GameService? gameService,
    this.homeMunicipalityId,
  }) : _rankingService = rankingService,
       _mapService = mapService,
       _gameService = gameService,
       street = street,
       level = street == null ? RankingLevel.district : RankingLevel.street;

  /// Hoe lang we wachten na de laatste letter voor we zoeken.
  static const Duration searchDelay = Duration(milliseconds: 300);

  final RankingService _rankingService;
  final GameService? _gameService;
  final MapService _mapService;
  Timer? _searchTimer;
  int _requestNumber = 0;
  bool _isDisposed = false;

  /// De gemeenten om uit te kiezen.
  List<Municipality> municipalities = const [];

  /// Het gekozen niveau.
  RankingLevel level;

  /// Rijk of punten.
  RankingType type = RankingType.empire;

  /// De gekozen gemeente (ook voor het niveau deelgemeente).
  Municipality? municipality;

  /// De gekozen deelgemeente.
  District? district;

  /// De straat, als het scherm vanuit de kaart geopend werd.
  final Street? street;

  /// De gemeente waar de speler het grootste rijk heeft (of null): die staat
  /// standaard gekozen, niet de eerste van België op naam.
  final String? homeMunicipalityId;

  /// De lijnen van de ranking.
  List<RankingEntry> entries = const [];

  /// `true` terwijl er geladen wordt.
  bool isLoading = true;

  /// Melding als laden mislukte, anders `null`.
  String? errorMessage;

  /// De huidige zoektekst.
  String query = '';

  /// De deelgemeenten van de gekozen gemeente.
  List<District> get districts => municipality?.districts ?? const [];

  /// `true` als het niveau straat gekozen is zonder straat.
  bool get needsStreet => level == RankingLevel.street && street == null;

  /// Sleutel van het gekozen gebied, of `null` als er (nog) geen is.
  String? get areaId => switch (level) {
    RankingLevel.street => street?.streetId,
    RankingLevel.district => district?.districtId,
    RankingLevel.municipality => municipality?.municipalityId,
    RankingLevel.province => municipality?.provinceId,
    RankingLevel.country => 'be',
  };

  /// `true` als er geladen is en niemand in de lijst staat.
  bool get isEmpty =>
      !isLoading && errorMessage == null && !needsStreet && entries.isEmpty;

  /// Het gekozen gebied als korte tekst voor de knop, bv. `Balen`.
  String get areaName => switch (level) {
    RankingLevel.street => street?.name ?? 'Kies een straat',
    RankingLevel.district => district?.name ?? municipality?.name ?? '…',
    RankingLevel.municipality => municipality?.name ?? '…',
    RankingLevel.province => 'Provincie van ${municipality?.name ?? '…'}',
    RankingLevel.country => 'Heel België',
  };

  /// De lijn van de ingelogde speler in deze ranking, of null.
  RankingEntry? get myEntry {
    for (final RankingEntry entry in entries) {
      if (entry.isMe) return entry;
    }
    return null;
  }

  /// `true` als er gezocht wordt (voor de juiste melding bij een lege lijst).
  bool get isSearching => query.trim().isNotEmpty;

  /// Laadt de gemeenten en daarna de ranking.
  Future<void> start() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      // Enkel ingeladen gemeenten: een gemeente in de wachtrij heeft nog
      // geen straten en dus geen ranking.
      municipalities = (await _mapService.fetchMunicipalities())
          .where((municipality) => municipality.loaded)
          .toList();
    } on ApiException catch (error) {
      errorMessage = error.message;
      isLoading = false;
      _notify();
      return;
    }
    _chooseDefaultArea();
    await load();
  }

  /// Opnieuw proberen na een fout.
  Future<void> retry() => municipalities.isEmpty ? start() : load();

  /// Laadt de ranking van het gekozen gebied. Een antwoord dat binnenkomt
  /// nadat er al een nieuwer verzoek vertrok, wordt genegeerd.
  Future<void> load() async {
    final int request = ++_requestNumber;
    final String? area = areaId;
    if (area == null) {
      entries = const [];
      isLoading = false;
      _notify();
      return;
    }
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      final List<RankingEntry> result = await _rankingService.fetchRanking(
        level: level,
        areaId: area,
        type: type,
        query: query,
      );
      if (request != _requestNumber) return;
      entries = result;
    } on ApiException catch (error) {
      if (request != _requestNumber) return;
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// De speler typt in het zoekveld: zoeken na een korte pauze.
  void search(String text) {
    query = text;
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, load);
  }

  /// Ander niveau kiezen.
  Future<void> changeLevel(RankingLevel newLevel) {
    level = newLevel;
    return load();
  }

  /// Rijk of punten kiezen.
  Future<void> changeType(RankingType newType) {
    type = newType;
    return load();
  }

  /// Andere gemeente kiezen; de deelgemeente wordt haar eerste.
  Future<void> selectMunicipality(Municipality choice) {
    municipality = choice;
    district = choice.districts.isEmpty ? null : choice.districts.first;
    return load();
  }

  /// Andere deelgemeente kiezen.
  Future<void> selectDistrict(District choice) {
    district = choice;
    return load();
  }

  /// Kiest de gemeente en deelgemeente van de straat, anders de gemeente
  /// van de speler, of anders de eerste.
  void _chooseDefaultArea() {
    if (municipalities.isEmpty) return;
    final String? streetDistrict = street?.districtId;
    municipality = municipalities.first;
    for (final Municipality candidate in municipalities) {
      if (candidate.municipalityId == homeMunicipalityId) {
        municipality = candidate;
      }
    }
    for (final Municipality candidate in municipalities) {
      if (candidate.districts.any((d) => d.districtId == streetDistrict)) {
        municipality = candidate;
      }
    }
    final List<District> options = districts;
    district = options.isEmpty
        ? null
        : options.firstWhere(
            (d) => d.districtId == streetDistrict,
            orElse: () => options.first,
          );
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  /// Meldknop: meldt de naam van een speler. Geeft een tekst voor de
  /// speler terug (gelukt of de fout).
  Future<String> reportPlayer(String playerName) async {
    final GameService? service = _gameService;
    if (service == null) return 'Melden kan hier niet.';
    try {
      await service.reportPlayer(playerName);
      return 'Bedankt, we bekijken de naam $playerName.';
    } on ApiException catch (error) {
      return error.message;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
