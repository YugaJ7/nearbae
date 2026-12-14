import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/app_state_views.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';
import 'package:share_plus/share_plus.dart';

/// Screen showing the shareable invite code and link for a circle.
class InviteFriendsPage extends StatefulWidget {
  /// Creates an [InviteFriendsPage].
  const new({
    required this.circleId,
    required this.circleName,
    required this.onDone,
    super.key,
  });

  /// ID of the circle whose invite link is loaded.
  final String circleId;

  /// Display name of the circle included in the share message.
  final String circleName;

  /// Called when the user finishes inviting friends.
  final VoidCallback onDone;

  @override
  State<InviteFriendsPage> createState() => _InviteFriendsPageState();
}

class _InviteFriendsPageState extends State<InviteFriendsPage> {
  Future<void> _copyCode(BuildContext context, String code) async {
    final l10n = context.l10n;
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    NbSnackBar.show(context, l10n.circles_invite_code_copied);
  }

  Future<void> _shareInvite(BuildContext context, InviteLink link) async {
    final l10n = context.l10n;
    final message = l10n.circles_invite_share_message(
      widget.circleName,
      link.url,
    );
    await SharePlus.instance.share(ShareParams(text: message));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return BlocBuilder<InviteCubit, InviteState>(
      builder: (context, state) {
        final isFullState = state is InviteFailure;
        return ScreenScaffold(
          isScrollable: !isFullState,
          header: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.circles_invite_title,
                        style: t.headingList.copyWith(color: c.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NbSpacing.md),
              const NbDivider(),
            ],
          ),
          body: switch (state) {
            InviteIdle() || InviteLoading() => const LoadingStateView(),
            InviteFailure(:final failure) => FailureStateView(
              failure: failure,
              supportEmail: AppContact.supportEmail,
              onRetry: () => context.read<InviteCubit>().load(widget.circleId),
            ),
            InviteLoaded(:final link) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NbIconBadge(icon: NbIcons.share2),
                const SizedBox(height: NbSpacing.xl),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.circles_invite_title,
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(height: NbSpacing.sm),
                Text(
                  l10n.circles_invite_body,
                  style: t.bodyDefault.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: NbSpacing.sectionGap),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bgSelected,
                    borderRadius: NbRadius.all(NbRadius.xl),
                    border: Border.all(color: c.borderStrong),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(NbSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.circles_verify_code_label,
                          style: t.captionDefault.copyWith(color: c.textMuted),
                        ),
                        const SizedBox(height: NbSpacing.xs),
                        SelectableText(
                          link.code,
                          style: t.titleLarge.copyWith(
                            fontFamily: nbFontMono,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: NbSpacing.sm),
                        Text(
                          link.url,
                          style: t.captionDefault.copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: NbSpacing.xl),
                NbButton(
                  label: l10n.circles_invite_share,
                  leadingIcon: NbIcons.share2,
                  onPressed: () => _shareInvite(context, link),
                ),
                const SizedBox(height: NbSpacing.md),
                NbButton(
                  label: l10n.circles_invite_copy_code,
                  variant: NbButtonVariant.secondary,
                  leadingIcon: NbIcons.copy,
                  onPressed: () => _copyCode(context, link.code),
                ),
              ],
            ),
          },
          bottomActions: NbButton(
            label: l10n.profile_setup_continue,
            variant: NbButtonVariant.secondary,
            onPressed: widget.onDone,
          ),
        );
      },
    );
  }
}
