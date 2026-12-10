import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/cubit/legal_acceptance_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Legal acceptance screen requiring 18+ age confirmation and acceptance of
/// the Terms & Conditions and Privacy Policy.
class LegalAcceptancePage extends StatelessWidget {
  /// Creates a [LegalAcceptancePage].
  ///
  /// Calls [onAccepted] when the user taps continue with both boxes checked,
  /// and [onOpenDocument] when the user taps either inline document link.
  const new({
    required this.onAccepted,
    required this.onOpenDocument,
    this.isUpdate = false,
    super.key,
  });

  /// Called when the user confirms 18+ and accepts the current legal terms.
  final VoidCallback onAccepted;

  /// Called when the user taps the Terms or Privacy Policy inline link.
  final ValueChanged<LegalDocument> onOpenDocument;

  /// Whether this screen is shown for an updated version of the legal terms.
  final bool isUpdate;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LegalAcceptanceCubit>(
      create: (_) => LegalAcceptanceCubit(),
      child: _LegalAcceptanceView(
        onAccepted: onAccepted,
        onOpenDocument: onOpenDocument,
        isUpdate: isUpdate,
      ),
    );
  }
}

class _LegalAcceptanceView extends StatelessWidget {
  const new({
    required this.onAccepted,
    required this.onOpenDocument,
    required this.isUpdate,
  });

  final VoidCallback onAccepted;
  final ValueChanged<LegalDocument> onOpenDocument;
  final bool isUpdate;

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;
    final title = isUpdate
        ? l10n.legal_reaccept_title
        : l10n.legal_accept_title;
    final body = isUpdate ? l10n.legal_reaccept_body : l10n.legal_accept_body;

    return BlocBuilder<LegalAcceptanceCubit, LegalAcceptanceState>(
      builder: (context, state) {
        final cubit = context.read<LegalAcceptanceCubit>();
        return ScreenScaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: NbSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: t.displayScreen.copyWith(color: c.textPrimary),
                ),
              ),
              const SizedBox(height: NbSpacing.md),
              Text(
                body,
                style: t.bodyDefault.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: NbSpacing.xl),
              ConsentCheckRow(
                value: state.ageConfirmed,
                onChanged: cubit.setAgeConfirmed,
                segments: [NbTextSegment(l10n.legal_accept_age)],
              ),
              const SizedBox(height: NbSpacing.xs),
              ConsentCheckRow(
                value: state.termsAccepted,
                onChanged: cubit.setTermsAccepted,
                segments: _buildTermsSegments(l10n),
              ),
            ],
          ),
          bottomActions: NbButton(
            label: l10n.legal_accept_continue,
            onPressed: state.canContinue ? onAccepted : null,
          ),
        );
      },
    );
  }

  List<NbTextSegment> _buildTermsSegments(AppLocalizations l10n) {
    const termsMarker = '\u0001';
    const privacyMarker = '\u0002';
    final template = l10n.legal_accept_terms(termsMarker, privacyMarker);

    final segments = <NbTextSegment>[];
    final buffer = StringBuffer();

    for (var i = 0; i < template.length; i++) {
      final ch = template[i];
      if (ch == termsMarker) {
        if (buffer.isNotEmpty) {
          segments.add(NbTextSegment(buffer.toString()));
          buffer.clear();
        }
        segments.add(
          NbTextSegment(
            l10n.legal_terms_link_text,
            onTap: () => onOpenDocument(LegalDocument.terms),
          ),
        );
      } else if (ch == privacyMarker) {
        if (buffer.isNotEmpty) {
          segments.add(NbTextSegment(buffer.toString()));
          buffer.clear();
        }
        segments.add(
          NbTextSegment(
            l10n.legal_privacy_link_text,
            onTap: () => onOpenDocument(LegalDocument.privacy),
          ),
        );
      } else {
        buffer.write(ch);
      }
    }

    if (buffer.isNotEmpty) {
      segments.add(NbTextSegment(buffer.toString()));
    }
    return segments;
  }
}
