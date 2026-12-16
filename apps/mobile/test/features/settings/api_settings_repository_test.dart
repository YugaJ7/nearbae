import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/settings/data/api_settings_repository.dart';

void main() {
  group('ApiSettingsRepository', () {
    test('can be constructed', () {
      expect(ApiSettingsRepository(), isNotNull);
    });
  });
}
