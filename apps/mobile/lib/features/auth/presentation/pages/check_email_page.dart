import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/cubit/resend_cooldown_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Presentation-only screen shown after a sign-in link has been sent to
/// [email].
class CheckEmailPage extends StatelessWidget {
  /// Creates a [CheckEmailPage].
  ///
  /// Starts the resend cooldown on open and restarts it after each resend tap.
  const new({
    required this.email,
    required this.onOpenMail,
    required this.onResend,
    required this.onChangeEmail,
    this.noMailApp = false,
    this.resentNotice = false,
    super.key,
  });

  /// Email address the sign-in link was sent to.
  final String email;

  /// Called when the user taps Open mail app.
  final VoidCallback onOpenMail;

  /// Called when the user taps Resend link after the cooldown expires.
  final VoidCallback onResend;

  /// Called when the user taps Use a different email.
  final VoidCallback onChangeEmail;

  /// Whether opening the mail app failed because no email app was found.
  final bool noMailApp;

  /// Whether a new sign-in link was just resent.
  final bool resentNotice;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ResendCooldownCubit>(
      create: (_) => ResendCooldownCubit()..start(),
      child: _CheckEmailView(
        email: email,
        onOpenMail: onOpenMail,
        onResend: onResend,
        onChangeEmail: onChangeEmail,
        noMailApp: noMailApp,
        resentNotice: resentNotice,
      ),
    );
  }
}

class _CheckEmailView extends StatelessWidget {
  const new({
    required this.email,
    required this.onOpenMail,
    required this.onResend,
    required this.onChangeEmail,
    required this.noMailApp,
    required this.resentNotice,
  });

  final String email;
  final VoidCallback onOpenMail;
  final VoidCallback onResend;
  final VoidCallback onChangeEmail;
  final bool noMailApp;
  final bool resentNotice;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return PopScope(
      child: BlocBuilder<ResendCooldownCubit, int>(
        builder: (context, seconds) {
          final cubit = context.read<ResendCooldownCubit>();
          final canResend = cubit.canResend;

          return ScreenScaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: NbSpacing.xl),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.auth_check_title,
                    style: t.displayScreen.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(height: NbSpacing.md),
                Text(
                  l10n.auth_check_body(email),
                  style: t.bodyDefault.copyWith(color: c.textMuted),
                ),
                if (noMailApp) ...[
                  const SizedBox(height: NbSpacing.lg),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.auth_check_no_mail_app,
                      style: t.bodyDefault.copyWith(color: c.textDanger),
                    ),
                  ),
                ],
                if (resentNotice) ...[
                  const SizedBox(height: NbSpacing.lg),
                  NbToast(
                    message: l10n.auth_check_resent,
                    tone: NbToastTone.success,
                  ),
                ],
              ],
            ),
            bottomActions: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NbButton(
                  label: l10n.auth_check_open_mail,
                  onPressed: onOpenMail,
                ),
                const SizedBox(height: NbSpacing.md),
                NbButton(
                  label: canResend
                      ? l10n.auth_check_resend
                      : l10n.auth_check_resend_in(seconds),
                  variant: NbButtonVariant.secondary,
                  onPressed: canResend
                      ? () {
                          cubit.start();
                          onResend();
                        }
                      : null,
                ),
                const SizedBox(height: NbSpacing.sm),
                NbButton(
                  label: l10n.auth_check_change_email,
                  variant: NbButtonVariant.text,
                  onPressed: onChangeEmail,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
