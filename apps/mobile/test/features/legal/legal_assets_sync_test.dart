import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const docs = ['terms.md', 'privacy.md'];

  for (final doc in docs) {
    test('bundled $doc is byte-identical to web/legal/$doc', () {
      final source = File('../../web/legal/$doc').readAsBytesSync();
      final bundled = File('assets/legal/$doc').readAsBytesSync();

      expect(
        bundled,
        equals(source),
        reason: 'Run python apps/mobile/tool/sync_legal.py',
      );
    });
  }
}
