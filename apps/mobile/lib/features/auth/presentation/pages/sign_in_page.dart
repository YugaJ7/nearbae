import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Presentation-only sign-in screen offering Google and email-link sign-in.
class SignInPage extends StatelessWidget {
  /// Creates a [SignInPage].
  ///
  /// Reports user actions via [onGoogle] and [onEmail]. When [isBusy] is true,
  /// both buttons are disabled and a live-region status message is shown.
  /// Displays [errorText] below the action buttons when non-null.
  const new({
    required this.onGoogle,
    required this.onEmail,
    this.isBusy = false,
    this.errorText,
    super.key,
  });

  /// Called when the user taps Continue with Google.
  final VoidCallback onGoogle;

  /// Called when the user taps Continue with email.
  final VoidCallback onEmail;

  /// Whether a sign-in request is currently in progress.
  final bool isBusy;

  /// Optional error message displayed under the sign-in buttons.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;
    final error = errorText;

    return PopScope(
      canPop: !isBusy,
      child: ScreenScaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: NbSpacing.xxl),
            NbLogo(semanticLabel: l10n.splash_logo_label),
            const SizedBox(height: NbSpacing.xl),
            Semantics(
              header: true,
              child: Text(
                l10n.auth_signin_title,
                style: t.displayScreen.copyWith(color: c.textPrimary),
              ),
            ),
            const SizedBox(height: NbSpacing.md),
            Text(
              l10n.auth_signin_body,
              style: t.bodyDefault.copyWith(color: c.textMuted),
            ),
          ],
        ),
        bottomActions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NbGoogleButton(
              label: l10n.auth_signin_google,
              onPressed: isBusy ? null : onGoogle,
            ),
            const SizedBox(height: NbSpacing.md),
            NbButton(
              label: l10n.auth_signin_email,
              variant: NbButtonVariant.secondary,
              onPressed: isBusy ? null : onEmail,
            ),
            if (isBusy) ...[
              const SizedBox(height: NbSpacing.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.auth_signing_in,
                  style: t.bodyDefault.copyWith(color: c.textMuted),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (error != null && error.isNotEmpty) ...[
              const SizedBox(height: NbSpacing.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: t.bodyDefault.copyWith(color: c.textDanger),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: NbSpacing.lg),
            Text(
              l10n.auth_signin_age_note,
              style: t.captionDefault.copyWith(color: c.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
