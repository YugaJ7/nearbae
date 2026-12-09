import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/config/app_env.dart';

AppEnv _env({
  String api = 'http://localhost:3000',
  String web = 'https://nearbae-in.web.app',
}) => AppEnv.validated(
  apiBaseUrl: api,
  socketUrl: api,
  webBaseUrl: web,
  firebaseAuthDomain: 'nearbae-in.firebaseapp.com',
  googleServerClientId: '',
  enableDevTools: false,
);

void main() {
  test('accepts http(s) URLs', () {
    expect(_env().apiBaseUrl, 'http://localhost:3000');
  });

  test('rejects a missing API URL with a helpful message', () {
    expect(
      () => _env(api: ''),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('API_BASE_URL'),
        ),
      ),
    );
  });

  test('rejects non-http schemes', () {
    expect(() => _env(web: 'ftp://nearbae'), throwsStateError);
  });
}
