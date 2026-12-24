// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:latlong2/latlong.dart';
import 'package:stepire_app/models/gps_point.dart';
import 'package:stepire_app/models/queued_walk.dart';
import 'package:stepire_app/models/walk.dart';
import 'package:stepire_app/models/walk_sort.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/walk_queue.dart';

/// Alle aanroepen rond de eigen wandelingen: doorsturen, opzoeken, aanpassen
/// en verwijderen.
class WalkService {
  WalkService({ApiClient? apiClient, WalkQueue? queue})
    : _apiClient = apiClient ?? ApiClient(),
      _queue = queue;

  /// Zo lang wacht de app op het bewaren van een wandeling. Langer dan
  /// gewoonlijk: de server rekent dan de punten uit en vraagt het weer op
  /// (samen tot ±30 seconden). Wie te vroeg opgeeft en later opnieuw
  /// verstuurt, krijgt de wandeling twee keer.
  static const Duration saveTimeout = Duration(seconds: 60);

  final ApiClient _apiClient;
  final WalkQueue? _queue;

  /// `true` als de server de wandeling zelf weigert (bv. te lang of
  /// ongeldig): opnieuw versturen helpt dan niet. Bij al de rest (geen
  /// netwerk, server even weg of overbelast, token verlopen) kan het later
  /// wel lukken en blijft de wandeling in de wachtrij.
  static bool _isRejected(ApiException error) {
    final int? status = error.statusCode;
    if (status == null || status < 400 || status >= 500) return false;
    return status != 401 && status != 408 && status != 429;
  }

  /// Stuurt een opgenomen wandeling door. Geeft de bewaarde wandeling terug,
  /// met punten en straten (of `isPending` als de punten nog volgen).
  Future<Walk> createWalk({
    required DateTime startedAt,
    required DateTime endedAt,
    required List<GpsPoint> points,
    String? name,
    String? groupWalkId,
  }) async {
    final QueuedWalk walk = QueuedWalk(
      queueId: startedAt.toUtc().toIso8601String(),
      name: name,
      startedAt: startedAt,
      endedAt: endedAt,
      points: points,
      groupWalkId: groupWalkId,
    );
    try {
      return await _post(walk);
    } on ApiException catch (error) {
      final WalkQueue? queue = _queue;
      if (_isRejected(error) || queue == null) rethrow;
      await queue.add(walk);
      return Walk.queued(
        name: name,
        startedAt: startedAt,
        endedAt: endedAt,
        distanceMeters: _distance(points),
      );
    }
  }

  /// Hoeveel wandelingen in de wachtrij wachten op netwerk.
  Future<int> queuedCount() async => (await _queue?.all())?.length ?? 0;

  /// Verstuurt de wachtrij, oudste eerst. Stopt bij de eerste fout die later
  /// kan overgaan (geen netwerk, server even weg, token verlopen): die
  /// wandeling blijft staan. Enkel een wandeling die de server zelf weigert
  /// (bv. te lang), gaat eruit. Geeft het aantal verstuurde wandelingen.
  Future<int> sendQueued() async {
    final WalkQueue? queue = _queue;
    if (queue == null) return 0;
    int sent = 0;
    for (final QueuedWalk walk in await queue.all()) {
      try {
        await _post(walk);
        sent++;
      } on ApiException catch (error) {
        if (!_isRejected(error)) break;
      }
      await queue.remove(walk.queueId);
    }
    return sent;
  }

  Future<Walk> _post(QueuedWalk walk) async {
    final String? name = walk.name;
    final Map<String, dynamic> body = await _apiClient.postJson('/walks', {
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      'startedAt': walk.startedAt.toUtc().toIso8601String(),
      'endedAt': walk.endedAt.toUtc().toIso8601String(),
      'points': walk.points.map((point) => point.toJson()).toList(),
      'groupWalkId': ?walk.groupWalkId,
    }, timeout: saveTimeout);
    return Walk.fromJson(body);
  }

  static int _distance(List<GpsPoint> points) {
    const Distance distance = Distance();
    double meters = 0;
    for (int i = 0; i + 1 < points.length; i++) {
      meters += distance.as(
        LengthUnit.Meter,
        LatLng(points[i].lat, points[i].lon),
        LatLng(points[i + 1].lat, points[i + 1].lon),
      );
    }
    return meters.round();
  }

  /// De eigen wandelingen, eventueel gefilterd op naam.
  Future<List<Walk>> fetchWalks({
    String query = '',
    WalkSort sort = WalkSort.date,
  }) async {
    final Map<String, String> params = {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      'sort': sort.apiValue,
    };
    final String path = Uri(path: '/walks', queryParameters: params).toString();
    final List<dynamic> body = await _apiClient.getList(path);
    return body
        .map((item) => Walk.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Eén wandeling, met spoor.
  Future<Walk> fetchWalk(String walkId) async {
    return Walk.fromJson(await _apiClient.getJson('/walks/$walkId'));
  }

  /// Past naam en notitie aan.
  Future<Walk> updateWalk(
    String walkId, {
    required String name,
    String? note,
  }) async {
    final Map<String, dynamic> body = await _apiClient.putJson(
      '/walks/$walkId',
      {'name': name.trim(), 'note': note?.trim()},
    );
    return Walk.fromJson(body);
  }

  /// Verwijdert een wandeling. De punten blijven.
  Future<void> deleteWalk(String walkId) {
    return _apiClient.delete('/walks/$walkId');
  }
}
