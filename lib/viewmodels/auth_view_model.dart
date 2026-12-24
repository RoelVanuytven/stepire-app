// De constructor gebruikt publieke namen zonder underscore: dat leest duidelijker.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter/foundation.dart';
import 'package:stepire_app/models/auth_session.dart';
import 'package:stepire_app/models/player.dart';
import 'package:stepire_app/services/api_client.dart';
import 'package:stepire_app/services/api_exception.dart';
import 'package:stepire_app/services/auth_service.dart';
import 'package:stepire_app/services/secure_token_storage.dart';
import 'package:stepire_app/services/token_storage.dart';
import 'package:stepire_app/viewmodels/auth_status.dart';

/// Houdt bij wie ingelogd is en meldt elke wijziging aan de schermen
/// ([ChangeNotifier]). Schermen roepen hier `login`, `logout`, … aan; dit
/// viewmodel praat met de [AuthService] en bewaart het token.
///
/// Fouten ([ApiException]) gaan door naar het scherm, dat ze toont.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({
    required AuthService authService,
    required this.tokenStorage,
    ApiClient? apiClient,
  }) : _authService = authService,
       apiClient =
           apiClient ?? ApiClient(tokenProvider: tokenStorage.readToken);

  /// Maakt het viewmodel voor de echte app: veilige opslag en een
  /// [ApiClient] die het token meestuurt en uitlogt bij een 401.
  factory AuthViewModel.create() {
    final TokenStorage storage = SecureTokenStorage();
    final ApiClient apiClient = ApiClient(tokenProvider: storage.readToken);
    final AuthViewModel viewModel = AuthViewModel(
      authService: AuthService(apiClient: apiClient),
      tokenStorage: storage,
      apiClient: apiClient,
    );
    apiClient.onUnauthorized = viewModel.handleUnauthorized;
    return viewModel;
  }

  final AuthService _authService;

  /// De client die het token meestuurt. Andere services (bv. de kaart)
  /// gebruiken dezelfde, zodat een geweigerd token overal tot uitloggen leidt.
  final ApiClient apiClient;

  /// Waar het token bewaard wordt.
  final TokenStorage tokenStorage;

  AuthStatus _status = AuthStatus.unknown;
  Player? _player;

  /// De huidige toestand: onbekend, uitgelogd of ingelogd.
  AuthStatus get status => _status;

  /// De ingelogde speler, of `null`.
  Player? get player => _player;

  /// Bij het starten van de app: is er nog een token van de vorige keer?
  ///
  /// Zonder netwerk blijft de speler ingelogd met het laatst bewaarde
  /// profiel. Enkel als de backend het token weigert (401), loggen we uit.
  Future<void> restoreSession() async {
    final String? token = await tokenStorage.readToken();
    if (token == null) {
      _setSignedOut();
      return;
    }
    try {
      final Player player = await _authService.fetchMe();
      await tokenStorage.savePlayer(player);
      _setSignedIn(player);
    } on ApiException catch (error) {
      final Player? cached = await tokenStorage.readPlayer();
      if (error.statusCode == 401 || cached == null) {
        await logout();
      } else {
        _setSignedIn(cached);
      }
    } on Object {
      // Een antwoord dat de app niet begrijpt: nooit op het startscherm
      // blijven hangen. Met een bewaard profiel verder, anders uitloggen.
      final Player? cached = await tokenStorage.readPlayer();
      if (cached == null) {
        await logout(unregister: false);
      } else {
        _setSignedIn(cached);
      }
    }
  }

  /// Maakt een account aan en logt meteen in.
  Future<void> register({
    required String playerName,
    required String email,
    required String password,
    required bool isThirteenOrOlder,
    String? parentEmail,
  }) async {
    final AuthSession session = await _authService.register(
      playerName: playerName,
      email: email,
      password: password,
      isThirteenOrOlder: isThirteenOrOlder,
      parentEmail: parentEmail,
    );
    await _startSession(session);
  }

  /// Logt in met e-mailadres en wachtwoord.
  Future<void> login({required String email, required String password}) async {
    final AuthSession session = await _authService.login(
      email: email,
      password: password,
    );
    await _startSession(session);
  }

  /// Haalt het profiel opnieuw op (bv. bij het openen van het profielscherm).
  Future<void> refreshProfile() async {
    final Player player = await _authService.fetchMe();
    await tokenStorage.savePlayer(player);
    _setSignedIn(player);
  }

  /// Haalt het profiel stil opnieuw op: zonder netwerk of bij een fout blijft
  /// het laatst bekende profiel staan. Gebruikt bij het openen van het
  /// tabblad Profiel en na een bewaarde wandeling, zodat rijk en punten
  /// nooit op een oude stand (bv. 0) blijven hangen.
  Future<void> refreshProfileQuietly() async {
    if (_status != AuthStatus.signedIn) return;
    try {
      await refreshProfile();
    } on ApiException {
      // Geen verbinding of server bezet: het bewaarde profiel blijft staan.
    }
  }

  /// Past spelersnaam en/of kleur aan.
  Future<void> updateProfile({String? playerName, String? color}) async {
    final Player player = await _authService.updateMe(
      playerName: playerName,
      color: color,
    );
    await tokenStorage.savePlayer(player);
    _setSignedIn(player);
  }

  /// Verwijdert het account op de backend en logt daarna uit.
  Future<void> deleteAccount() async {
    await _authService.deleteMe();
    // De backend wiste de gsm's al mee met het account.
    await logout(unregister: false);
  }

  /// Wist het token: de app toont opnieuw het welkomscherm.
  ///
  /// Met [unregister] loopt eerst [beforeLogout] (bv. de gsm afmelden voor
  /// pushmeldingen), zolang het token nog geldig is.
  Future<void> logout({bool unregister = true}) async {
    final Future<void> Function()? hook = beforeLogout;
    beforeLogout = null;
    if (unregister && hook != null) {
      try {
        await hook();
      } on Exception {
        // Afmelden mislukt: toch uitloggen.
      }
    }
    await tokenStorage.clear();
    _setSignedOut();
  }

  /// Loopt vlak voor het uitloggen, met het token nog geldig; of null.
  Future<void> Function()? beforeLogout;

  /// De backend weigerde het token (verlopen of account weg): uitloggen,
  /// zonder nog iets naar de backend te sturen.
  void handleUnauthorized() {
    if (_status == AuthStatus.signedIn) {
      logout(unregister: false);
    }
  }

  Future<void> _startSession(AuthSession session) async {
    await tokenStorage.save(token: session.token, player: session.player);
    _setSignedIn(session.player);
  }

  void _setSignedIn(Player player) {
    _player = player;
    _status = AuthStatus.signedIn;
    notifyListeners();
  }

  void _setSignedOut() {
    _player = null;
    _status = AuthStatus.signedOut;
    notifyListeners();
  }
}
