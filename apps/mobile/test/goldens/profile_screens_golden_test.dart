import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/pages/profile_setup_page.dart';

import '../helpers/golden_app.dart';

void _noopDraft(ProfileDraft _) {}

void main() {
  mobileScreenGoldenTest(
    'ProfileSetupPage',
    fileName: 'profile_setup_page',
    scenarios: {
      'default': () => const ProfileSetupPage(
        onSubmit: _noopDraft,
      ),
    },
  );
}
