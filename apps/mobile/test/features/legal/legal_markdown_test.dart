import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/legal/domain/legal_markdown.dart';

void main() {
  group('parseLegalMarkdown', () {
    test('parses front-matter with quoted date and CRLF line endings', () {
      const source =
          '---\r\n'
          'title: "Nearbae Terms"\r\n'
          'version: 1.0\r\n'
          'effective_date: "10th December, 2026"\r\n'
          '---\r\n'
          '\r\n'
          '# Heading\r\n';

      final parsed = parseLegalMarkdown(source);
      expect(parsed.title, 'Nearbae Terms');
      expect(parsed.version, '1.0');
      expect(parsed.effectiveDate, '10th December, 2026');
      expect(parsed.blocks, hasLength(1));
    });

    test('throws FormatException when front-matter is missing', () {
      expect(
        () => parseLegalMarkdown('# No front-matter\n\nBody.'),
        throwsFormatException,
      );
    });

    test('throws FormatException when closing delimiter is missing', () {
      expect(
        () => parseLegalMarkdown('---\ntitle: Test\nversion: 1.0\n'),
        throwsFormatException,
      );
    });

    test('throws FormatException when version is missing', () {
      expect(
        () => parseLegalMarkdown('---\ntitle: Test\n---\n\nBody.'),
        throwsFormatException,
      );
    });

    test('parses heading levels, joined paragraphs, bullets, and numbered', () {
      const source = '''
---
title: Doc
version: 1.0
effective_date: "1 Jan 2026"
---

# Top Heading

## Section Heading

First line of paragraph
second line of paragraph.

- Bullet one
- Bullet two

1. First step
2. Second step
''';

      final parsed = parseLegalMarkdown(source);
      expect(parsed.blocks, hasLength(7));

      final h1 = parsed.blocks[0] as LegalHeading;
      expect(h1.level, 1);
      expect(h1.spans.single.text, 'Top Heading');

      final h2 = parsed.blocks[1] as LegalHeading;
      expect(h2.level, 2);
      expect(h2.spans.single.text, 'Section Heading');

      final para = parsed.blocks[2] as LegalParagraph;
      expect(
        para.spans.single.text,
        'First line of paragraph second line of paragraph.',
      );

      final b1 = parsed.blocks[3] as LegalBullet;
      expect(b1.spans.single.text, 'Bullet one');

      final b2 = parsed.blocks[4] as LegalBullet;
      expect(b2.spans.single.text, 'Bullet two');

      final n1 = parsed.blocks[5] as LegalNumbered;
      expect(n1.number, 1);
      expect(n1.spans.single.text, 'First step');

      final n2 = parsed.blocks[6] as LegalNumbered;
      expect(n2.number, 2);
      expect(n2.spans.single.text, 'Second step');
    });

    test('parses bold, links, and keeps unmatched ** literal', () {
      const source = '''
---
title: Doc
version: 1.0
effective_date: "1 Jan 2026"
---

Hello **world** and [Privacy](https://example.com/privacy) and **unclosed.
''';

      final parsed = parseLegalMarkdown(source);
      final para = parsed.blocks.single as LegalParagraph;
      expect(para.spans, [
        const LegalSpan(text: 'Hello '),
        const LegalSpan(text: 'world', bold: true),
        const LegalSpan(text: ' and '),
        const LegalSpan(
          text: 'Privacy',
          linkUrl: 'https://example.com/privacy',
        ),
        const LegalSpan(text: ' and **unclosed.'),
      ]);
    });

    test('parses pipe tables and skips separator row', () {
      const source = '''
---
title: Doc
version: 1.0
effective_date: "1 Jan 2026"
---

| Data | Purpose |
| ---- | ------- |
| **Email** | Sign-in |
| Location | Matching |
''';

      final parsed = parseLegalMarkdown(source);
      expect(parsed.blocks, hasLength(1));

      final table = parsed.blocks.single as LegalTable;
      expect(table.header, [
        [const LegalSpan(text: 'Data')],
        [const LegalSpan(text: 'Purpose')],
      ]);
      expect(table.rows, hasLength(2));
      expect(table.rows[0], [
        [const LegalSpan(text: 'Email', bold: true)],
        [const LegalSpan(text: 'Sign-in')],
      ]);
      expect(table.rows[1], [
        [const LegalSpan(text: 'Location')],
        [const LegalSpan(text: 'Matching')],
      ]);
    });

    test('parses real web/legal/terms.md and privacy.md', () {
      final termsSource = File('../../web/legal/terms.md').readAsStringSync();
      final privacySource = File('../../web/legal/privacy.md')
          .readAsStringSync();

      final terms = parseLegalMarkdown(termsSource);
      final privacy = parseLegalMarkdown(privacySource);

      expect(terms.version, '1.0');
      expect(terms.blocks, isNotEmpty);

      expect(privacy.version, '1.0');
      expect(privacy.blocks.whereType<LegalTable>(), isNotEmpty);
    });
  });
}
