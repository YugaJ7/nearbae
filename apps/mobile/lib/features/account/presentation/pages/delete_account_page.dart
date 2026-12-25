import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/sub_page_header.dart';
import 'package:nearbae/features/account/presentation/cubit/delete_account_cubit.dart';
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Explains and performs account deletion (Play requirement, ADR 0036).
///
/// Also reachable while suspended, where the profile summary is unknown.
/// Expects a [DeleteAccountCubit] above it.
class DeleteAccountPage extends StatelessWidget {
  /// Creates a [DeleteAccountPage].
  const new({super.key});

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<DeleteAccountCubit>();
    final confirmed = await NbConfirmDialog.show(
      context,
      title: l10n.delete_account_dialog_title,
      message: l10n.delete_account_dialog_body,
      confirmLabel: l10n.delete_account_confirm,
      cancelLabel: l10n.common_cancel,
      destructive: true,
    );
    if ((confirmed ?? false) && !cubit.isClosed) await cubit.delete();
  }

  void _onChanged(BuildContext context, DeleteAccountState state) {
    final l10n = context.l10n;
    switch (state) {
      case DeleteAccountDeleted():
        NbSnackBar.show(context, l10n.delete_account_done);
        context.read<SessionBloc>().add(const SessionSignOutRequested());
      case DeleteAccountFailed(:final failure):
        NbSnackBar.show(
          context,
          failureMessage(l10n, failure, supportEmail: AppContact.supportEmail),
        );
        // A new sign-in is needed first. Also the answer when an earlier try
        // went through but its response was lost.
        if (failure case ApiFailure(isUnauthenticated: true)) {
          context.read<SessionBloc>().add(const SessionSignOutRequested());
        }
      case DeleteAccountIdle() || DeleteAccountDeleting():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.select<SessionBloc, SessionUser?>(
      (bloc) => switch (bloc.state) {
        SessionReady(:final user) => user,
        _ => null,
      },
    );

    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listener: _onChanged,
      builder: (context, state) {
        final isBusy =
            state is DeleteAccountDeleting || state is DeleteAccountDeleted;
        return PopScope(
          canPop: !isBusy,
          child: ScreenScaffold(
            header: SubPageHeader(
              title: l10n.delete_account_confirm,
              fallbackRoute: AppRoutes.profile,
              isEnabled: !isBusy,
            ),
            body: _Body(user: user),
            bottomActions: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NbButton(
                  label: l10n.delete_account_keep,
                  onPressed: isBusy
                      ? null
                      : () => popOrGo(context, AppRoutes.profile),
                ),
                const SizedBox(height: NbSpacing.md),
                NbButton(
                  label: l10n.delete_account_confirm,
                  variant: NbButtonVariant.secondary,
                  isDestructive: true,
                  isLoading: isBusy,
                  onPressed: isBusy ? null : () => unawaited(_confirm(context)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const new({required this.user});

  final SessionUser? user;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.nbColors;
    final user = this.user;
    final name = user?.displayName?.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ExcludeSemantics(
          child: NbMapCard(
            icon: NbIcons.trash2,
            height: NbSizes.mapCardCompactHeight,
          ),
        ),
        const SizedBox(height: NbSpacing.lg),
        SubPageIntro(
          title: l10n.delete_account_title,
          body: l10n.delete_account_body,
        ),
        const SizedBox(height: NbSpacing.lg),
        if (user != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: NbSpacing.lg,
              vertical: NbSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: c.bgSurface,
              borderRadius: NbRadius.all(NbRadius.md),
              border: Border.all(color: c.borderDefault),
            ),
            child: Column(
              children: [
                if (name != null && name.isNotEmpty)
                  DetailRow(
                    label: l10n.delete_account_name,
                    value: name,
                    isEmphasised: true,
                  ),
                DetailRow(
                  label: l10n.delete_account_saved,
                  value: formatAmountInr(l10n, user.feesSavedInr),
                  isEmphasised: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: NbSpacing.lg),
          if (user.activeGroupId != null) ...[
            NbPrivacyNote(
              text: l10n.delete_account_active_group,
              icon: NbIcons.triangleAlert,
            ),
            const SizedBox(height: NbSpacing.sm),
          ],
        ],
        NbPrivacyNote(text: l10n.delete_account_timing, icon: NbIcons.clock),
      ],
    );
  }
}
