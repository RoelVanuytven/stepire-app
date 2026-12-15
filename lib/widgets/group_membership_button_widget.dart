import 'package:flutter/material.dart';
import 'package:stepire_app/models/group.dart';
import 'package:stepire_app/widgets/primary_button_widget.dart';

/// De knop om aan te sluiten bij een groep of ze te verlaten. De eigenaar
/// kan niet vertrekken; die ziet een uitleg in plaats van een knop.
class GroupMembershipButtonWidget extends StatelessWidget {
  const GroupMembershipButtonWidget({
    super.key,
    required this.group,
    required this.isBusy,
    required this.onJoin,
    required this.onLeave,
  });

  /// De groep.
  final Group group;

  /// `true` terwijl aansluiten of verlaten loopt.
  final bool isBusy;

  /// Aansluiten.
  final VoidCallback onJoin;

  /// Verlaten.
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    if (group.isOwner) {
      return Text(
        'Dit is jouw groep. Je kan ze aanpassen of verwijderen.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    if (group.isMember) {
      return OutlinedButton.icon(
        onPressed: isBusy ? null : onLeave,
        icon: const Icon(Icons.logout),
        label: const Text('Groep verlaten'),
      );
    }
    return PrimaryButtonWidget(
      label: 'Aansluiten',
      icon: Icons.group_add_outlined,
      isLoading: isBusy,
      onPressed: onJoin,
    );
  }
}
