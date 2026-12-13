import 'package:nearbae/features/legal/domain/legal_document.dart';
import 'package:nearbae/features/legal/presentation/pages/legal_acceptance_page.dart';

import '../helpers/golden_app.dart';

void _noop() {}
void _noopDoc(LegalDocument _) {}

void main() {
  mobileScreenGoldenTest(
    'LegalAcceptancePage',
    fileName: 'legal_acceptance_page',
    scenarios: {
      'default': () => const LegalAcceptancePage(
        onAccepted: _noop,
        onOpenDocument: _noopDoc,
      ),
    },
  );
}
