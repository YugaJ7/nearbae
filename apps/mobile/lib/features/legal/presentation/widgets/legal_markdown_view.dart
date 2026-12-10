import 'package:material_ui/material_ui.dart';
import 'package:nearbae/features/legal/domain/legal_markdown.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Renders a parsed [LegalText] document using Nearbae design tokens.
class LegalMarkdownView extends StatelessWidget {
  /// Creates a [LegalMarkdownView] for [text].
  const new({required this.text, super.key});

  /// Parsed legal document to render.
  final LegalText text;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < text.blocks.length; i++) ...[
          if (i > 0) _spacingBefore(text.blocks[i]),
          _buildBlock(context, text.blocks[i]),
        ],
      ],
    );
  }

  Widget _spacingBefore(LegalBlock block) {
    return switch (block) {
      LegalHeading(level: 1) => const SizedBox(height: NbSpacing.xl),
      LegalHeading() => const SizedBox(height: NbSpacing.lg),
      LegalTable() => const SizedBox(height: NbSpacing.md),
      LegalParagraph() => const SizedBox(height: NbSpacing.md),
      LegalBullet() || LegalNumbered() => const SizedBox(height: NbSpacing.xs),
    };
  }

  Widget _buildBlock(BuildContext context, LegalBlock block) {
    final c = context.nbColors;
    final t = context.nbText;

    return switch (block) {
      LegalHeading(:final level, :final spans) => Semantics(
        header: true,
        child: _buildRichText(
          context,
          spans: spans,
          baseStyle: (level == 1 ? t.titleLarge : t.headingSection).copyWith(
            color: c.textPrimary,
          ),
        ),
      ),
      LegalParagraph(:final spans) => _buildRichText(
        context,
        spans: spans,
        baseStyle: t.bodyDefault.copyWith(color: c.textSecondary),
      ),
      LegalBullet(:final spans) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: NbSpacing.lg,
            child: Text(
              '•',
              style: t.bodyDefault.copyWith(color: c.textSecondary),
            ),
          ),
          Expanded(
            child: _buildRichText(
              context,
              spans: spans,
              baseStyle: t.bodyDefault.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
      LegalNumbered(:final number, :final spans) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: NbSpacing.xl,
            child: Text(
              '$number.',
              style: t.bodyDefault.copyWith(color: c.textSecondary),
            ),
          ),
          Expanded(
            child: _buildRichText(
              context,
              spans: spans,
              baseStyle: t.bodyDefault.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ),
      LegalTable(:final header, :final rows) => _buildTable(
        context,
        header: header,
        rows: rows,
      ),
    };
  }

  Widget _buildTable(
    BuildContext context, {
    required List<List<LegalSpan>> header,
    required List<List<List<LegalSpan>>> rows,
  }) {
    final c = context.nbColors;
    final t = context.nbText;
    final headerStyle = t.bodyStrong.copyWith(color: c.textPrimary);
    final cellStyle = t.bodyDefault.copyWith(color: c.textSecondary);
    const maxCellWidth = NbSizes.contentMaxWidth / 2;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: c.borderDefault),
        children: [
          TableRow(
            decoration: BoxDecoration(color: c.bgRaised),
            children: [
              for (final cell in header)
                Padding(
                  padding: const EdgeInsets.all(NbSpacing.sm),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: maxCellWidth),
                    child: _buildRichText(
                      context,
                      spans: cell,
                      baseStyle: headerStyle,
                    ),
                  ),
                ),
            ],
          ),
          for (final row in rows)
            TableRow(
              children: [
                for (final cell in row)
                  Padding(
                    padding: const EdgeInsets.all(NbSpacing.sm),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: maxCellWidth),
                      child: _buildRichText(
                        context,
                        spans: cell,
                        baseStyle: cellStyle,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildRichText(
    BuildContext context, {
    required List<LegalSpan> spans,
    required TextStyle baseStyle,
  }) {
    final c = context.nbColors;
    final t = context.nbText;

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          for (final span in spans)
            TextSpan(
              text: span.text,
              style: _spanStyle(
                span,
                baseStyle: baseStyle,
                boldWeight: t.bodyStrong.fontWeight,
                accentColor: c.textAccent,
              ),
            ),
        ],
      ),
    );
  }

  TextStyle? _spanStyle(
    LegalSpan span, {
    required TextStyle baseStyle,
    required FontWeight? boldWeight,
    required Color accentColor,
  }) {
    if (!span.bold && span.linkUrl == null) return null;
    return baseStyle.copyWith(
      fontWeight: span.bold ? boldWeight : baseStyle.fontWeight,
      color: span.linkUrl != null ? accentColor : baseStyle.color,
    );
  }
}
