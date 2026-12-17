@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden.dart';

void main() {
  group('NbUnderlineField goldens', () {
    nbGoldenTest(
      'NbUnderlineField',
      fileName: 'molecules_underline_field',
      width: 342,
      scenarios: {
        'item with aside': () => NbUnderlineField(
          hint: 'e.g. Cold coffee',
          controller: TextEditingController(text: 'Cold coffee'),
          aside: '1 item',
        ),
        'amount with prefix and aside': () => NbUnderlineField(
          hint: 'e.g. 58',
          controller: TextEditingController(text: '58'),
          prefixText: '₹',
          aside: 'Estimated amount',
          keyboardType: TextInputType.number,
        ),
        'medium size with prefix and aside': () => NbUnderlineField(
          hint: 'e.g. 59',
          controller: TextEditingController(text: '59'),
          prefixText: '₹',
          aside: 'More to add',
          keyboardType: TextInputType.number,
          size: NbUnderlineFieldSize.medium,
        ),
        'with error': () => const NbUnderlineField(
          hint: 'e.g. Cold coffee',
          aside: '1 item',
          errorText: 'Enter what you need.',
        ),
      },
    );
  });
}
