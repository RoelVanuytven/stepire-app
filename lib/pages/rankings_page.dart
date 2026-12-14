import 'package:flutter/material.dart';
import 'package:stepire_app/widgets/coming_soon_widget.dart';

/// Scherm Rankings: wie heeft het grootste rijk per straat, deelgemeente en gemeente (plakje 5).
class RankingsPage extends StatelessWidget {
  const RankingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rankings')),
      body: const SafeArea(
        child: ComingSoonWidget(
          icon: Icons.emoji_events_outlined,
          what: 'De rankings',
        ),
      ),
    );
  }
}
