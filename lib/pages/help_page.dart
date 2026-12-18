import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/help_topic.dart';
import 'package:stepire_app/widgets/help_topic_widget.dart';

/// *Hoe werkt Stepire?*: alle spelregels kort en in gewone taal (Nielsen H10:
/// hulp en documentatie). Bereikbaar vanuit het welkomscherm en Profiel.
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hoe werkt Stepire?')),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: HelpTopic.all.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, index) => HelpTopicWidget(topic: HelpTopic.all[index]),
      ),
    );
  }
}
