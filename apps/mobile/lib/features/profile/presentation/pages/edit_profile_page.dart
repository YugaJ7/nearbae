import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/app/router/app_routes.dart';
import 'package:nearbae/core/config/app_contact.dart';
import 'package:nearbae/core/errors/failure_message.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/widgets/sub_page_header.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:nearbae/features/session/domain/session_user.dart';
import 'package:nearbae/features/session/presentation/bloc/session_bloc.dart';
import 'package:nearbae/features/session/presentation/bloc/session_event.dart';
import 'package:nearbae/features/session/presentation/bloc/session_state.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Edits the signed-in user's profile and leaves once it is saved.
class EditProfilePage extends StatelessWidget {
  /// Creates an [EditProfilePage].
  const new({super.key});

  static ProfileDraft _draftOf(SessionUser user) => ProfileDraft(
    name: user.displayName ?? '',
    gender: user.gender ?? ProfileGender.preferNot,
    avatarColor: user.avatarColor ?? AvatarColorId.neutral,
    upiId: user.upiId,
  );

  static bool _didFinishSaving(SessionState previous, SessionState current) =>
      previous is SessionReady &&
      previous.isSubmitting &&
      current is SessionReady &&
      !current.isSubmitting;

  void _onSaved(BuildContext context, SessionState state) {
    if (state is! SessionReady) return;
    final l10n = context.l10n;
    final failure = state.actionFailure;
    NbSnackBar.show(
      context,
      failure == null
          ? l10n.profile_edit_saved
          : failureMessage(
              l10n,
              failure,
              supportEmail: AppContact.supportEmail,
            ),
    );
    if (failure == null) popOrGo(context, AppRoutes.profile);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SessionBloc, SessionState>(
      listenWhen: _didFinishSaving,
      listener: _onSaved,
      builder: (context, state) {
        // Signed out meanwhile: the router is already leaving this page.
        if (state is! SessionReady) return const SizedBox.shrink();
        return ProfileSetupPage(
          isEditing: true,
          initial: _draftOf(state.user),
          isSubmitting: state.isSubmitting,
          onSubmit: (draft) =>
              context.read<SessionBloc>().add(SessionProfileSubmitted(draft)),
        );
      },
    );
  }
}
