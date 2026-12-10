import 'package:meta/meta.dart';

/// Parsed legal document with front-matter metadata and structured blocks.
final class LegalText {
  /// Creates a parsed [LegalText].
  const new({
    required this.title,
    required this.version,
    required this.effectiveDate,
    required this.blocks,
  });

  /// Document title from front-matter.
  final String title;

  /// Document version string from front-matter.
  final String version;

  /// Effective date string from front-matter.
  final String effectiveDate;

  /// Ordered content blocks in the document body.
  final List<LegalBlock> blocks;
}

/// A single inline text run with optional bold styling and link URL.
@immutable
final class LegalSpan {
  /// Creates a [LegalSpan].
  const new({
    required this.text,
    this.bold = false,
    this.linkUrl,
  });

  /// Visible text content.
  final String text;

  /// Whether this span is rendered in bold.
  final bool bold;

  /// Optional destination URL for link spans.
  final String? linkUrl;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LegalSpan &&
          runtimeType == other.runtimeType &&
          text == other.text &&
          bold == other.bold &&
          linkUrl == other.linkUrl;

  @override
  int get hashCode => Object.hash(text, bold, linkUrl);
}

/// A structural block in a parsed legal Markdown document.
sealed class LegalBlock {
  /// Creates a [LegalBlock].
  const new();
}

/// A Markdown heading (`#`, `##`, …).
final class LegalHeading extends LegalBlock {
  /// Creates a [LegalHeading] with [level] and inline [spans].
  const new({required this.level, required this.spans});

  /// Heading level (1 for `#`, 2 for `##`, etc.).
  final int level;

  /// Inline spans forming the heading text.
  final List<LegalSpan> spans;
}

/// A body paragraph.
final class LegalParagraph extends LegalBlock {
  /// Creates a [LegalParagraph] with inline [spans].
  const new({required this.spans});

  /// Inline spans forming the paragraph text.
  final List<LegalSpan> spans;
}

/// An unordered list item (`- …`).
final class LegalBullet extends LegalBlock {
  /// Creates a [LegalBullet] with inline [spans].
  const new({required this.spans});

  /// Inline spans forming the bullet text.
  final List<LegalSpan> spans;
}

/// An ordered list item (`1. …`).
final class LegalNumbered extends LegalBlock {
  /// Creates a [LegalNumbered] item with [number] and inline [spans].
  const new({required this.number, required this.spans});

  /// Item number parsed from the Markdown prefix.
  final int number;

  /// Inline spans forming the item text.
  final List<LegalSpan> spans;
}

/// A pipe-delimited Markdown table.
final class LegalTable extends LegalBlock {
  /// Creates a [LegalTable] with [header] cells and data [rows].
  const new({required this.header, required this.rows});

  /// Header row cells, each a list of inline spans.
  final List<List<LegalSpan>> header;

  /// Body rows, each a list of cells containing inline spans.
  final List<List<List<LegalSpan>>> rows;
}

final RegExp _headingPattern = RegExp(r'^(#{1,6})\s+(.+)$');
final RegExp _bulletPattern = RegExp(r'^-\s+(.+)$');
final RegExp _numberedPattern = RegExp(r'^(\d+)\.\s+(.+)$');
final RegExp _separatorCellPattern = RegExp(r'^:?-{3,}:?$');

/// Parses [source] Markdown with leading YAML-style `---` front-matter into
/// a [LegalText].
///
/// Throws a [FormatException] if front-matter or `version` is missing.
LegalText parseLegalMarkdown(String source) {
  final normalized = source.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final lines = normalized.split('\n');

  if (lines.isEmpty || lines.first.trim() != '---') {
    throw const FormatException('Missing leading front-matter delimiter.');
  }

  var closingIndex = -1;
  for (var i = 1; i < lines.length; i++) {
    if (lines[i].trim() == '---') {
      closingIndex = i;
      break;
    }
  }
  if (closingIndex == -1) {
    throw const FormatException('Missing closing front-matter delimiter.');
  }

  final meta = <String, String>{};
  for (var i = 1; i < closingIndex; i++) {
    final line = lines[i].trim();
    if (line.isEmpty) continue;
    final colonIndex = line.indexOf(':');
    if (colonIndex <= 0) continue;
    final key = line.substring(0, colonIndex).trim();
    final rawValue = line.substring(colonIndex + 1).trim();
    meta[key] = _stripQuotes(rawValue);
  }

  final version = meta['version'] ?? '';
  if (version.isEmpty) {
    throw const FormatException('Missing required "version" in front-matter.');
  }

  final title = meta['title'] ?? '';
  final effectiveDate = meta['effective_date'] ?? '';

  final blocks = _parseBlocks(lines.sublist(closingIndex + 1));

  return LegalText(
    title: title,
    version: version,
    effectiveDate: effectiveDate,
    blocks: blocks,
  );
}

String _stripQuotes(String value) {
  if (value.length >= 2) {
    final first = value[0];
    final last = value[value.length - 1];
    if ((first == '"' && last == '"') || (first == "'" && last == "'")) {
      return value.substring(1, value.length - 1);
    }
  }
  return value;
}

List<LegalBlock> _parseBlocks(List<String> lines) {
  final blocks = <LegalBlock>[];
  final paragraphLines = <String>[];

  void flushParagraph() {
    if (paragraphLines.isEmpty) return;
    final joined = paragraphLines.join(' ');
    blocks.add(LegalParagraph(spans: _parseInline(joined)));
    paragraphLines.clear();
  }

  var i = 0;
  while (i < lines.length) {
    final trimmed = lines[i].trim();

    if (trimmed.isEmpty) {
      flushParagraph();
      i++;
      continue;
    }

    final headingMatch = _headingPattern.firstMatch(trimmed);
    if (headingMatch != null) {
      flushParagraph();
      blocks.add(
        LegalHeading(
          level: headingMatch.group(1)!.length,
          spans: _parseInline(headingMatch.group(2)!.trim()),
        ),
      );
      i++;
      continue;
    }

    final bulletMatch = _bulletPattern.firstMatch(trimmed);
    if (bulletMatch != null) {
      flushParagraph();
      blocks.add(
        LegalBullet(spans: _parseInline(bulletMatch.group(1)!.trim())),
      );
      i++;
      continue;
    }

    final numberedMatch = _numberedPattern.firstMatch(trimmed);
    if (numberedMatch != null) {
      flushParagraph();
      blocks.add(
        LegalNumbered(
          number: int.parse(numberedMatch.group(1)!),
          spans: _parseInline(numberedMatch.group(2)!.trim()),
        ),
      );
      i++;
      continue;
    }

    if (_isPipeRow(trimmed) &&
        i + 1 < lines.length &&
        _isSeparatorRow(lines[i + 1].trim())) {
      flushParagraph();
      final header = _splitPipeRow(trimmed).map(_parseInline).toList();
      i += 2; // Skip header and separator row.
      final rows = <List<List<LegalSpan>>>[];
      while (i < lines.length && _isPipeRow(lines[i].trim())) {
        rows.add(_splitPipeRow(lines[i].trim()).map(_parseInline).toList());
        i++;
      }
      blocks.add(LegalTable(header: header, rows: rows));
      continue;
    }

    paragraphLines.add(trimmed);
    i++;
  }

  flushParagraph();
  return blocks;
}

bool _isPipeRow(String line) => line.startsWith('|') && line.endsWith('|');

bool _isSeparatorRow(String line) {
  if (!_isPipeRow(line)) return false;
  final cells = _splitPipeRow(line);
  if (cells.isEmpty) return false;
  return cells.every(_separatorCellPattern.hasMatch);
}

List<String> _splitPipeRow(String line) {
  var inner = line;
  if (inner.startsWith('|')) inner = inner.substring(1);
  if (inner.endsWith('|')) inner = inner.substring(0, inner.length - 1);
  return inner.split('|').map((cell) => cell.trim()).toList();
}

List<LegalSpan> _parseInline(String input, {bool bold = false}) {
  final spans = <LegalSpan>[];
  final buffer = StringBuffer();

  void flushPlain() {
    if (buffer.isEmpty) return;
    spans.add(LegalSpan(text: buffer.toString(), bold: bold));
    buffer.clear();
  }

  var i = 0;
  while (i < input.length) {
    if (!bold &&
        i + 1 < input.length &&
        input[i] == '*' &&
        input[i + 1] == '*') {
      final closeIndex = input.indexOf('**', i + 2);
      if (closeIndex != -1) {
        flushPlain();
        final inner = input.substring(i + 2, closeIndex);
        if (inner.isNotEmpty) {
          spans.addAll(_parseInline(inner, bold: true));
        }
        i = closeIndex + 2;
        continue;
      }
    }

    if (input[i] == '[') {
      final mid = input.indexOf('](', i + 1);
      if (mid != -1) {
        final end = input.indexOf(')', mid + 2);
        if (end != -1) {
          final linkText = input.substring(i + 1, mid);
          final url = input.substring(mid + 2, end);
          flushPlain();
          spans.add(
            LegalSpan(text: linkText, bold: bold, linkUrl: url),
          );
          i = end + 1;
          continue;
        }
      }
    }

    buffer.write(input[i]);
    i++;
  }

  flushPlain();
  return spans;
}
