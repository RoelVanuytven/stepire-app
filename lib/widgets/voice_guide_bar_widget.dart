import 'package:flutter/material.dart';
import 'package:stepire_app/config/app_spacing.dart';
import 'package:stepire_app/models/planned_loop.dart';
import 'package:stepire_app/services/flutter_tts_voice_service.dart';
import 'package:stepire_app/services/voice_service.dart';
import 'package:stepire_app/viewmodels/record_walk_view_model.dart';
import 'package:stepire_app/viewmodels/voice_guide_view_model.dart';

/// Balk op het opnamescherm voor de gesproken route: wat er komt ("Over 60 m
/// linksaf · Kerkstraat") en een knop om de spraak aan of uit te zetten.
///
/// Maakt zelf de [VoiceGuideViewModel] voor deze opname en ruimt die op als
/// het scherm sluit; de spraak loopt dus zolang het opnamescherm open is, ook
/// met de gsm vergrendeld in je zak.
class VoiceGuideBarWidget extends StatefulWidget {
  const VoiceGuideBarWidget({
    super.key,
    required this.viewModel,
    this.loop,
    this.voice,
  });

  /// De opname waarnaar de spraak luistert.
  final RecordWalkViewModel viewModel;

  /// De lus die je koos, of null.
  final PlannedLoop? loop;

  /// De spraakmotor (tests geven een nep-versie mee).
  final VoiceService? voice;

  @override
  State<VoiceGuideBarWidget> createState() => _VoiceGuideBarWidgetState();
}

class _VoiceGuideBarWidgetState extends State<VoiceGuideBarWidget> {
  late final VoiceGuideViewModel _guide = VoiceGuideViewModel(
    viewModel: widget.viewModel,
    voice: widget.voice ?? FlutterTtsVoiceService(),
    loop: widget.loop,
  )..start();

  @override
  void dispose() {
    _guide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _guide,
      builder: (context, _) {
        final ThemeData theme = Theme.of(context);
        final bool offRoute = _guide.navigator?.offRoute ?? false;
        final String text =
            _guide.banner ??
            (_guide.enabled ? 'Spraak staat aan' : 'Spraak staat uit');
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: Row(
            children: [
              Icon(
                offRoute
                    ? Icons.wrong_location_outlined
                    : Icons.assistant_direction_outlined,
                color: offRoute
                    ? theme.colorScheme.error
                    : theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    text,
                    style: theme.textTheme.bodyLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              IconButton(
                tooltip: _guide.enabled
                    ? 'Spraak uitzetten'
                    : 'Spraak aanzetten',
                icon: Icon(
                  _guide.enabled
                      ? Icons.volume_up_outlined
                      : Icons.volume_off_outlined,
                ),
                onPressed: _guide.toggle,
              ),
            ],
          ),
        );
      },
    );
  }
}
