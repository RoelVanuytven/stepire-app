import 'dart:async';
import 'package:flutter/material.dart';
import 'package:stepire_app/pages/group_walk_page.dart';
import 'package:stepire_app/pages/groups_page.dart';
import 'package:stepire_app/pages/map_page.dart';
import 'package:stepire_app/pages/profile_page.dart';
import 'package:stepire_app/pages/rankings_page.dart';
import 'package:stepire_app/pages/walks_page.dart';
import 'package:stepire_app/services/deep_link_service.dart';
import 'package:stepire_app/services/group_walk_service.dart';
import 'package:stepire_app/services/offline_services.dart';
import 'package:stepire_app/services/push_service.dart';
import 'package:stepire_app/services/walk_queue.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/viewmodels/auth_view_model.dart';
import 'package:stepire_app/viewmodels/game_events_view_model.dart';
import 'package:stepire_app/viewmodels/group_walk_view_model.dart';
import 'package:stepire_app/viewmodels/walk_queue_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';

/// De schil van de app: de navigatiebalk onderaan met de vijf hoofdschermen.
///
/// [IndexedStack] houdt elk scherm in leven, zodat je bij het wisselen niet
/// telkens opnieuw moet laden of je scrollpositie verliest. Daardoor wordt het
/// Profiel maar één keer opgebouwd: het profiel laadt daarom opnieuw bij het
/// openen van het tabblad Profiel en na elke bewaarde wandeling.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// Plaats van Profiel in de navigatiebalk.
  static const int _profileIndex = 4;

  int _selectedIndex = 0;

  /// Gebeurtenissen tussen de schermen (na een wandeling laadt de kaart opnieuw).
  final GameEventsViewModel _events = GameEventsViewModel();
  WalkQueueViewModel? _queue;
  PushService? _push;
  final DeepLinkService _deepLinks = DeepLinkService();
  StreamSubscription<String>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _events.addListener(_refreshProfile);
    // QR-code van een groepswandeling gescand met de camera: meteen meedoen.
    _linkSubscription = _deepLinks.links.listen(_openLink);
    unawaited(
      _deepLinks.initialLink().then((link) {
        if (link != null) _openLink(link);
      }),
    );
  }

  Future<void> _openLink(String link) async {
    if (!mounted || GroupWalkService.codeFrom(link) == null) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final GroupWalkViewModel walk = GroupWalkViewModel(
      groupWalkService: GroupWalkService(
        apiClient: AuthScopeWidget.read(context).apiClient,
      ),
    );
    if (!await walk.join(link)) {
      messenger.showSnackBar(SnackBar(content: Text(walk.errorMessage ?? '')));
      walk.dispose();
      return;
    }
    await navigator.push<void>(
      MaterialPageRoute(builder: (_) => GroupWalkPage(viewModel: walk)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pushmeldingen: deze gsm aanmelden, en afmelden vlak voor het uitloggen.
    if (_push == null) {
      final AuthViewModel auth = AuthScopeWidget.read(context);
      _push = PushService(apiClient: auth.apiClient);
      auth.beforeLogout = _push!.stop;
      unawaited(_push!.start(onMessage: _showPush));
    }
    // Wandelingen die zonder netwerk bewaard werden, versturen zodra het kan.
    final WalkQueue? queue = OfflineServices.queue;
    if (_queue == null && queue != null) {
      _queue = WalkQueueViewModel(
        walkService: WalkService(
          apiClient: AuthScopeWidget.read(context).apiClient,
          queue: queue,
        ),
        onSent: _events.notifyWalkSaved,
      )..start();
    }
  }

  void _showPush(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void dispose() {
    _events.removeListener(_refreshProfile);
    _events.dispose();
    _queue?.dispose();
    unawaited(_linkSubscription?.cancel());
    unawaited(_deepLinks.dispose());
    super.dispose();
  }

  static const List<Widget> _pages = [
    MapPage(),
    WalksPage(),
    RankingsPage(),
    GroupsPage(),
    ProfilePage(),
  ];

  void _onDestinationSelected(int index) {
    if (index == _profileIndex) _refreshProfile();
    setState(() {
      _selectedIndex = index;
    });
  }

  /// Rijk en punten stil opnieuw ophalen (na een wandeling of bij het openen
  /// van Profiel). Een fout laat het laatst bekende profiel staan.
  void _refreshProfile() {
    unawaited(AuthScopeWidget.read(context).refreshProfileQuietly());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameEventsScopeWidget(
        events: _events,
        child: IndexedStack(index: _selectedIndex, children: _pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Kaart',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_walk),
            label: 'Wandelingen',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Rankings',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Groepen',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profiel',
          ),
        ],
      ),
    );
  }
}
