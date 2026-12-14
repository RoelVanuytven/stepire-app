import 'package:flutter/widgets.dart';
import 'package:stepire_app/viewmodels/game_events_view_model.dart';

/// Geeft het [GameEventsViewModel] door aan de schermen onder de
/// navigatiebalk, zonder het via elke constructor te moeten meegeven.
class GameEventsScopeWidget extends InheritedWidget {
  const GameEventsScopeWidget({
    super.key,
    required this.events,
    required super.child,
  });

  /// De gebeurtenissen.
  final GameEventsViewModel events;

  /// Het viewmodel, of `null` als er geen scope boven dit scherm staat (bv. in
  /// een test van één scherm).
  static GameEventsViewModel? maybeOf(BuildContext context) {
    return context
        .getInheritedWidgetOfExactType<GameEventsScopeWidget>()
        ?.events;
  }

  @override
  bool updateShouldNotify(GameEventsScopeWidget oldWidget) {
    return events != oldWidget.events;
  }
}
