import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/app_state_views.dart';
import 'package:nearbae/core/widgets/sub_page_header.dart';
import 'package:nearbae/features/profile/presentation/avatar_colors.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/presentation/cubit/blocked_users_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Lists the people the user has blocked, with an Unblock button each.
///
/// Expects a [BlockedUsersCubit] above it.
class BlockedUsersPage extends StatelessWidget {
  /// Creates a [BlockedUsersPage].
  const new({super.key});

  void _onChanged(BuildContext context, BlockedUsersState state) {
    if (state is! BlockedUsersLoaded) return;
    final l10n = context.l10n;
    final failure = state.actionFailure;
    if (failure != null) {
      NbSnackBar.show(
        context,
        failureMessage(l10n, failure, supportEmail: AppContact.supportEmail),
      );
    } else if (state.lastUnblocked case final user?) {
      NbSnackBar.show(context, l10n.blocked_unblocked(user.name));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<BlockedUsersCubit, BlockedUsersState>(
      listener: _onChanged,
      builder: (context, state) {
        void retry() => unawaited(context.read<BlockedUsersCubit>().load());
        return ScreenScaffold(
          isScrollable: false,
          header: SubPageHeader(
            title: l10n.blocked_title,
            fallbackRoute: AppRoutes.profile,
          ),
          body: switch (state) {
            BlockedUsersLoading() => const LoadingStateView(),
            BlockedUsersOffline() => OfflineStateView(onRetry: retry),
            BlockedUsersError(:final failure) => FailureStateView(
              failure: failure,
              supportEmail: AppContact.supportEmail,
              onRetry: retry,
            ),
            BlockedUsersLoaded(:final users, :final unblocking) => _BlockedList(
              users: users,
              unblocking: unblocking,
            ),
          },
        );
      },
    );
  }
}

class _BlockedList extends StatelessWidget {
  const new({required this.users, required this.unblocking});

  final List<BlockedUser> users;
  final Set<String> unblocking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Intro first, then one row per person (or the empty card).
    final rowCount = users.isEmpty ? 1 : users.length;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: NbSpacing.xl),
      itemCount: rowCount + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: NbSpacing.md),
            child: SubPageIntro(
              title: l10n.blocked_title,
              body: l10n.blocked_subtitle,
            ),
          );
        }
        if (users.isEmpty) return const _EmptyCard();
        final user = users[index - 1];
        return _BlockedRow(
          key: ValueKey(user.id),
          user: user,
          isBusy: unblocking.contains(user.id),
        );
      },
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    return Container(
      padding: const EdgeInsets.all(NbSpacing.lg),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: NbRadius.all(NbRadius.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: NbPrivacyNote(
        text: context.l10n.blocked_empty,
        icon: NbIcons.shieldCheck,
      ),
    );
  }
}

class _BlockedRow extends StatelessWidget {
  const new({required this.user, required this.isBusy, super.key});

  final BlockedUser user;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = user.avatarColor?.toNbColor().resolve(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NbSpacing.md),
          child: Row(
            children: [
              ExcludeSemantics(
                child: NbAvatar(
                  name: user.name,
                  size: NbAvatarSize.md,
                  fillColor: colors?.fill,
                  foregroundColor: colors?.foreground,
                ),
              ),
              const SizedBox(width: NbSpacing.md),
              Expanded(
                child: Text(
                  user.name,
                  style: context.nbText.bodyStrong.copyWith(
                    color: context.nbColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: NbSpacing.sm),
              NbButton(
                label: l10n.blocked_unblock,
                semanticLabel: l10n.blocked_unblock_semantic(user.name),
                variant: NbButtonVariant.secondary,
                compact: true,
                isExpanded: false,
                isLoading: isBusy,
                onPressed: isBusy
                    ? null
                    : () => unawaited(
                        context.read<BlockedUsersCubit>().unblock(user),
                      ),
              ),
            ],
          ),
        ),
        const NbDivider(),
      ],
    );
  }
}
