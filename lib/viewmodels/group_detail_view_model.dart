// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/group_service.dart';

/// De toestand van één groep: laden, en aansluiten, verlaten of verwijderen.
///
/// Aansluiten en verlaten zetten [isBusy] zolang ze lopen, zodat de knop niet
/// twee keer gebruikt wordt. Een fout gaat als [ApiException] terug naar de
/// pagina, die ze als melding toont.
class GroupDetailViewModel extends ChangeNotifier {
  GroupDetailViewModel({
    required GroupService groupService,
    required this.groupId,
  }) : _groupService = groupService;

  final GroupService _groupService;
  bool _isDisposed = false;

  /// De groep die getoond wordt.
  final String groupId;

  /// De groep, of `null` zolang ze niet geladen is.
  Group? group;

  /// `true` terwijl de groep geladen wordt.
  bool isLoading = true;

  /// `true` terwijl aansluiten of verlaten loopt.
  bool isBusy = false;

  /// Melding als laden mislukte, anders `null`.
  String? errorMessage;

  /// Laadt de groep met haar leden.
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      group = await _groupService.fetchGroup(groupId);
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Sluit aan bij de groep.
  Future<void> join() => _busy(() async {
    group = await _groupService.joinGroup(groupId);
  });

  /// Verlaat de groep en laadt ze opnieuw (zonder jou als lid).
  Future<void> leave() => _busy(() async {
    await _groupService.leaveGroup(groupId);
    group = await _groupService.fetchGroup(groupId);
  });

  /// Verwijdert de groep (enkel de eigenaar).
  Future<void> delete() => _groupService.deleteGroup(groupId);

  /// Na aanpassen: de nieuwe versie tonen.
  void replace(Group updated) {
    group = updated;
    _notify();
  }

  Future<void> _busy(Future<void> Function() action) async {
    isBusy = true;
    _notify();
    try {
      await action();
    } finally {
      isBusy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
