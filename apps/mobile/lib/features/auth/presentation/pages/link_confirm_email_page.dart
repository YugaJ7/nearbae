import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_form_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Presentation-only screen asking the user to re-enter their email when a
/// sign-in link is opened on a different device.
class LinkConfirmEmailPage extends StatelessWidget {
  /// Creates a [LinkConfirmEmailPage].
  ///
  /// Calls [onSubmit] with a trimmed, lowercased valid email address. Shows a
  /// loading indicator and disables input while [isBusy] is true.
  const new({
    required this.onSubmit,
    this.isBusy = false,
    super.key,
  });

  /// Called with the validated, trimmed, lowercased email address.
  final ValueChanged<String> onSubmit;

  /// Whether link verification is currently in progress.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EmailFormCubit>(
      create: (_) => EmailFormCubit(),
      child: _LinkConfirmEmailView(
        onSubmit: onSubmit,
        isBusy: isBusy,
      ),
    );
  }
}

class _LinkConfirmEmailView extends StatefulWidget {
  const new({
    required this.onSubmit,
    required this.isBusy,
  });

  final ValueChanged<String> onSubmit;
  final bool isBusy;

  @override
  State<_LinkConfirmEmailView> createState() => _LinkConfirmEmailViewState();
}

class _LinkConfirmEmailViewState extends State<_LinkConfirmEmailView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (widget.isBusy) return;
    final email = context.read<EmailFormCubit>().submit();
    if (email != null) {
      widget.onSubmit(email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;

    return PopScope(
      canPop: !widget.isBusy,
      child: BlocBuilder<EmailFormCubit, EmailFormState>(
        builder: (context, state) {
          final cubit = context.read<EmailFormCubit>();

          return ScreenScaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: NbSpacing.xl),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.auth_link_confirm_title,
                    style: t.displayScreen.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(height: NbSpacing.md),
                Text(
                  l10n.auth_link_confirm_body,
                  style: t.bodyDefault.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: NbSpacing.xl),
                Text(
                  l10n.auth_email_field_label,
                  style: t.labelDefault.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: NbSpacing.sm),
                NbInput(
                  controller: _controller,
                  hint: l10n.auth_email_field_hint,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.done,
                  isEnabled: !widget.isBusy,
                  errorText: state.hasError ? l10n.auth_email_invalid : null,
                  onChanged: cubit.emailChanged,
                  onSubmitted: (_) => _handleSubmit(context),
                ),
              ],
            ),
            bottomActions: NbButton(
              label: l10n.auth_link_confirm_submit,
              isLoading: widget.isBusy,
              onPressed: widget.isBusy ? null : () => _handleSubmit(context),
            ),
          );
        },
      ),
    );
  }
}
