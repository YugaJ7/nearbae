import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Phase 5 group screen informing users that group chat, payments, and order
/// tracking arrive in the next update.
class GroupPlaceholderPage extends StatelessWidget {
  /// Creates a [GroupPlaceholderPage] for [groupId].
  const new({required this.groupId, super.key});

  /// Identifier of the matched group.
  final String groupId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ScreenScaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: NbSpacing.xxl),
        child: EmptyHint(
          icon: NbIcons.users,
          title: l10n.group_placeholder_title,
          body: l10n.group_placeholder_body,
        ),
      ),
    );
  }
}
