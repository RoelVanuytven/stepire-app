import 'dart:async';

import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/street.dart';
import 'package:stepire_app/models/street_story.dart';
import 'package:stepire_app/pages/story_suggestion_page.dart';
import 'package:stepire_app/services/link_service.dart';
import 'package:stepire_app/services/story_service.dart';
import 'package:stepire_app/viewmodels/street_story_view_model.dart';
import 'package:stepire_app/widgets/auth_scope_widget.dart';
import 'package:stepire_app/widgets/birthday_chip_widget.dart';
import 'package:stepire_app/widgets/loading_widget.dart';
import 'package:stepire_app/widgets/message_widget.dart';
import 'package:stepire_app/widgets/story_locked_widget.dart';
import 'package:stepire_app/widgets/story_none_widget.dart';
import 'package:stepire_app/widgets/story_unlocked_widget.dart';

/// Scherm Straatverhaal: naar wie of wat de straat genoemd is. Op slot tot je
/// de straat gewandeld hebt; zonder verhaal kan je er zelf een voorstellen.
class StreetStoryPage extends StatefulWidget {
  const StreetStoryPage({
    super.key,
    required this.storyService,
    required this.streetId,
    required this.streetName,
    this.linkService,
  });

  /// Om het verhaal te laden en voorstellen te doen.
  final StoryService storyService;

  /// De straat.
  final String streetId;

  /// Naam van de straat (titel terwijl het verhaal laadt).
  final String streetName;

  /// Opent links in de browser; standaard url_launcher.
  final LinkService? linkService;

  /// Opent het verhaal van [street] met de API-client van de ingelogde speler.
  static Future<void> open(BuildContext context, Street street) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StreetStoryPage(
          storyService: StoryService(
            apiClient: AuthScopeWidget.read(context).apiClient,
          ),
          streetId: street.streetId,
          streetName: street.name,
        ),
      ),
    );
  }

  @override
  State<StreetStoryPage> createState() => _StreetStoryPageState();
}

class _StreetStoryPageState extends State<StreetStoryPage> {
  late final StreetStoryViewModel _viewModel = StreetStoryViewModel(
    storyService: widget.storyService,
    streetId: widget.streetId,
  );
  late final LinkService _links = widget.linkService ?? LinkService();

  @override
  void initState() {
    super.initState();
    unawaited(_viewModel.load());
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _open(String url) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final bool opened = await _links.open(url);
    if (!opened && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('De link kon niet geopend worden')),
      );
    }
  }

  Future<void> _suggest() async {
    final bool? sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => StorySuggestionPage(
          storyService: widget.storyService,
          streetId: widget.streetId,
          streetName: widget.streetName,
        ),
      ),
    );
    if (sent == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bedankt! Een beheerder bekijkt je voorstel.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.streetName)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) => _body(),
        ),
      ),
    );
  }

  Widget _body() {
    final StreetStory? story = _viewModel.story;
    if (_viewModel.isLoading && story == null) {
      return const LoadingWidget(label: 'Straatverhaal laden…');
    }
    if (story == null) {
      return MessageWidget(
        icon: Icons.cloud_off,
        title: 'Straatverhaal niet geladen',
        message: _viewModel.errorMessage,
        actionLabel: 'Opnieuw proberen',
        onAction: _viewModel.load,
        isError: true,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (story.birthday != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: BirthdayChipWidget(birthday: story.birthday!),
            ),
            Text(story.birthday!.description),
            const SizedBox(height: AppSpacing.lg),
          ],
          switch (story.status) {
            StoryStatus.unlocked => StoryUnlockedWidget(
              story: story,
              onOpenLink: _open,
            ),
            StoryStatus.locked => StoryLockedWidget(story: story),
            StoryStatus.none => StoryNoneWidget(
              streetName: story.streetName,
              onSuggest: _suggest,
              onOpenMapComplete: () => _open(story.suggestUrl),
            ),
          },
        ],
      ),
    );
  }
}
