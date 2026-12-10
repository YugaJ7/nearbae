import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_form_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Presentation-only screen for entering an email address to receive a sign-in
/// link.
class EmailEntryPage extends StatelessWidget {
  /// Creates an [EmailEntryPage].
  ///
  /// Calls [onSubmit] with a trimmed, lowercased valid email address. Shows a
  /// loading state on the submit button while [isSending] is true and displays
  /// [errorText] when provided.
  const new({
    required this.onSubmit,
    this.initialEmail,
    this.isSending = false,
    this.errorText,
    super.key,
  });

  /// Called with the validated, trimmed, lowercased email address.
  final ValueChanged<String> onSubmit;

  /// Optional email used to prefill the input field.
  final String? initialEmail;

  /// Whether the sign-in link request is currently in progress.
  final bool isSending;

  /// Optional external error message shown on the email field.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EmailFormCubit>(
      create: (_) => EmailFormCubit(initialEmail: initialEmail),
      child: _EmailEntryView(
        onSubmit: onSubmit,
        initialEmail: initialEmail,
        isSending: isSending,
        errorText: errorText,
      ),
    );
  }
}

class _EmailEntryView extends StatefulWidget {
  const new({
    required this.onSubmit,
    required this.initialEmail,
    required this.isSending,
    required this.errorText,
  });

  final ValueChanged<String> onSubmit;
  final String? initialEmail;
  final bool isSending;
  final String? errorText;

  @override
  State<_EmailEntryView> createState() => _EmailEntryViewState();
}

class _EmailEntryViewState extends State<_EmailEntryView> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSubmit(BuildContext context) {
    if (widget.isSending) return;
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
      canPop: !widget.isSending,
      child: BlocBuilder<EmailFormCubit, EmailFormState>(
        builder: (context, state) {
          final cubit = context.read<EmailFormCubit>();
          final fieldError = state.hasError
              ? l10n.auth_email_invalid
              : widget.errorText;

          return ScreenScaffold(
            header: Row(
              children: [
                NbIconButton(
                  icon: NbIcons.arrowLeft,
                  semanticLabel: l10n.common_back,
                  onPressed: widget.isSending
                      ? null
                      : () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: NbSpacing.lg),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.auth_email_title,
                    style: t.displayScreen.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(height: NbSpacing.md),
                Text(
                  l10n.auth_email_body,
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
                  isEnabled: !widget.isSending,
                  errorText: fieldError,
                  onChanged: cubit.emailChanged,
                  onSubmitted: (_) => _handleSubmit(context),
                ),
              ],
            ),
            bottomActions: NbButton(
              label: l10n.auth_email_send,
              isLoading: widget.isSending,
              onPressed: widget.isSending ? null : () => _handleSubmit(context),
            ),
          );
        },
      ),
    );
  }
}
