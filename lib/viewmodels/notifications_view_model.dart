// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/app_notification.dart';
import 'package:stepire_app/models/notification_list.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/notification_service.dart';

/// Je meldingen: voor het belletje (aantal ongelezen) en het scherm
/// Meldingen (de lijst, met laden, fout, leeg en gevuld).
class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel({required NotificationService notificationService})
    : _notificationService = notificationService;

  final NotificationService _notificationService;
  NotificationList _list = NotificationList.empty;
  bool _isDisposed = false;

  /// `true` zolang de lijst geladen wordt.
  bool isLoading = false;

  /// Foutmelding als laden mislukte, anders null.
  String? errorMessage;

  /// De meldingen, nieuwste eerst.
  List<AppNotification> get items => _list.items;

  /// Aantal ongelezen (voor het belletje).
  int get unreadCount => _list.unreadCount;

  /// Laadt de meldingen (met laadtoestand en foutmelding).
  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    _notify();
    try {
      _list = await _notificationService.fetch();
    } on ApiException catch (error) {
      errorMessage = error.message;
    }
    isLoading = false;
    _notify();
  }

  /// Werkt het aantal ongelezen stil bij (bv. na een wandeling).
  Future<void> refresh() async {
    try {
      _list = await _notificationService.fetch();
      _notify();
    } on ApiException {
      // Het belletje mag zwijgen als de server even weg is.
    }
  }

  /// Markeert alles als gelezen. De lijst blijft staan; het belletje wordt 0.
  Future<void> markAllRead() async {
    if (_list.unreadCount == 0) return;
    try {
      await _notificationService.markAllRead();
      _list = NotificationList(unreadCount: 0, items: _list.items);
      _notify();
    } on ApiException {
      // Volgende keer opnieuw.
    }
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
