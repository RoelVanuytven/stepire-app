import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/viewmodels/walk_queue_view_model.dart';
import 'package:stepire_app/services/walk_service.dart';
import 'package:stepire_app/services/walk_queue.dart';
import 'package:stepire_app/services/offline_services.dart';
import 'package:stepire_app/pages/groups_page.dart';
import 'package:stepire_app/pages/map_page.dart';
import 'package:stepire_app/pages/profile_page.dart';
import 'package:stepire_app/pages/rankings_page.dart';
import 'package:stepire_app/pages/walks_page.dart';
import 'package:stepire_app/viewmodels/game_events_view_model.dart';
import 'package:stepire_app/widgets/game_events_scope_widget.dart';

/// De schil van de app: de navigatiebalk onderaan met de vijf hoofdschermen.
///
/// [IndexedStack] houdt elk scherm in leven, zodat je bij het wisselen niet
/// telkens opnieuw moet laden of je scrollpositie verliest.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  /// Gebeurtenissen tussen de schermen (na een wandeling laadt de kaart opnieuw).
  final GameEventsViewModel _events = GameEventsViewModel();
  WalkQueueViewModel? _queue;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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

  @override
  void dispose() {
    _events.dispose();
    _queue?.dispose();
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
    setState(() {
      _selectedIndex = index;
    });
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
