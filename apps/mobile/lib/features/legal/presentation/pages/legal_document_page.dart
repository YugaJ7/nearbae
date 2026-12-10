import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/domain/legal_markdown.dart';
import 'package:nearbae/features/legal/presentation/widgets/legal_markdown_view.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Displays an offline bundled [LegalDocument] (Terms & Conditions or Privacy
/// Policy).
class LegalDocumentPage extends StatefulWidget {
  /// Creates a [LegalDocumentPage] for [document].
  ///
  /// An optional [bundle] may be provided for testing; defaults to
  /// [DefaultAssetBundle.of].
  const new({
    required this.document,
    this.bundle,
    super.key,
  });

  /// Which legal document to load and display.
  final LegalDocument document;

  /// Optional asset bundle override for tests.
  final AssetBundle? bundle;

  @override
  State<LegalDocumentPage> createState() => _LegalDocumentPageState();
}

class _LegalDocumentPageState extends State<LegalDocumentPage> {
  Future<LegalText>? _documentFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _documentFuture ??= _loadDocument(
      widget.bundle ?? DefaultAssetBundle.of(context),
    );
  }

  Future<LegalText> _loadDocument(AssetBundle bundle) async {
    final raw = await bundle.loadString(widget.document.assetPath);
    return parseLegalMarkdown(raw);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nbColors;
    final t = context.nbText;
    final l10n = context.l10n;
    final title = switch (widget.document) {
      LegalDocument.terms => l10n.legal_terms_title,
      LegalDocument.privacy => l10n.legal_privacy_title,
    };

    return ScreenScaffold(
      isScrollable: false,
      header: Row(
        children: [
          NbIconButton(
            icon: NbIcons.arrowLeft,
            semanticLabel: l10n.common_back,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: NbSpacing.md),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: t.headingList.copyWith(color: c.textPrimary),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<LegalText>(
        future: _documentFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _LegalLoadingView();
          }

          final parsed = snapshot.data;
          if (snapshot.hasError || parsed == null) {
            return StateScreen(
              icon: NbIcons.triangleAlert,
              title: title,
              body: l10n.error_unknown,
            );
          }

          final trimmed = _withoutLeadingH1(parsed);
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: NbSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (trimmed.effectiveDate.isNotEmpty) ...[
                  Text(
                    l10n.legal_version_label(
                      trimmed.version,
                      trimmed.effectiveDate,
                    ),
                    style: t.captionDefault.copyWith(color: c.textMuted),
                  ),
                  const SizedBox(height: NbSpacing.md),
                  const NbDivider(),
                  const SizedBox(height: NbSpacing.lg),
                ],
                LegalMarkdownView(text: trimmed),
              ],
            ),
          );
        },
      ),
    );
  }

  LegalText _withoutLeadingH1(LegalText text) {
    if (text.blocks.isNotEmpty) {
      final first = text.blocks.first;
      if (first is LegalHeading && first.level == 1) {
        return LegalText(
          title: text.title,
          version: text.version,
          effectiveDate: text.effectiveDate,
          blocks: text.blocks.sublist(1),
        );
      }
    }
    return text;
  }
}

class _LegalLoadingView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NbSkeleton(width: NbSizes.contentMaxWidth / 2),
        SizedBox(height: NbSpacing.lg),
        NbSkeleton(),
        SizedBox(height: NbSpacing.sm),
        NbSkeleton(),
        SizedBox(height: NbSpacing.sm),
        NbSkeleton(width: NbSizes.contentMaxWidth / 2),
      ],
    );
  }
}
