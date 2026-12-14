import 'package:flutter/foundation.dart';

/// Meldt gebeurtenissen die meerdere schermen aangaan. Na een wandeling moet
/// de kaart opnieuw laden, zodat veroverde straten meteen kleuren.
class GameEventsViewModel extends ChangeNotifier {
  /// Een wandeling is bewaard.
  void notifyWalkSaved() {
    notifyListeners();
  }
}
