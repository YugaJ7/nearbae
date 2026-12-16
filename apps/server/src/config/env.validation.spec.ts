import { EnvValidationError, validateEnv } from './env.validation';

const SECRET_URI = 'mongodb+srv://user:sup3r-s3cret@cluster.example.net/nearbae';

function serviceAccount(fields: Record<string, unknown> = {}): string {
  const json = {
    project_id: 'nearbae-in',
    client_email: 'server@nearbae-in.iam.gserviceaccount.com',
    private_key: ['-----BEGIN PRIVATE KEY-----', 'sup3r-s3cret', '-----END PRIVATE KEY-----'].join(
      '\n',
    ),
    ...fields,
  };
  return Buffer.from(JSON.stringify(json), 'utf8').toString('base64');
}
const SERVICE_ACCOUNT = serviceAccount();

function baseEnv(overrides: Record<string, string | undefined> = {}): Record<string, unknown> {
  return {
    NODE_ENV: 'development',
    PORT: '3000',
    LOG_LEVEL: 'debug',
    MONGODB_URI: SECRET_URI,
    FIREBASE_PROJECT_ID: 'nearbae-in',
    FIREBASE_SERVICE_ACCOUNT_BASE64: SERVICE_ACCOUNT,
    CORS_ORIGINS: 'https://nearbae-in.web.app, https://nearbae-in.firebaseapp.com',
    WEB_BASE_URL: 'https://nearbae-in.web.app',
    APP_CHECK_ENFORCE: 'true',
    DEFAULT_FEE_SAVED_INR: '30',
    ENABLE_DEV_ROUTES: 'false',
    ADMIN_UIDS: '',
    ...overrides,
  };
}

function expectRejected(raw: Record<string, unknown>, keyword: string): void {
  let caught: unknown;
  try {
    validateEnv(raw);
  } catch (error) {
    caught = error;
  }
  expect(caught).toBeInstanceOf(EnvValidationError);
  const message = (caught as Error).message;
  expect(message).toContain(keyword);
  expect(message).not.toContain('sup3r-s3cret');
}

describe('validateEnv', () => {
  it('parses a valid development environment', () => {
    const env = validateEnv(baseEnv({ ADMIN_UIDS: 'uidA, uidB,' }));

    expect(env).toEqual({
      NODE_ENV: 'development',
      PORT: 3000,
      LOG_LEVEL: 'debug',
      MONGODB_URI: SECRET_URI,
      FIREBASE_PROJECT_ID: 'nearbae-in',
      FIREBASE_SERVICE_ACCOUNT_BASE64: SERVICE_ACCOUNT,
      CORS_ORIGINS: ['https://nearbae-in.web.app', 'https://nearbae-in.firebaseapp.com'],
      WEB_BASE_URL: 'https://nearbae-in.web.app',
      APP_CHECK_ENFORCE: true,
      DEFAULT_FEE_SAVED_INR: 30,
      ENABLE_DEV_ROUTES: false,
      CIRCLES_ENABLED: false,
      INTENT_LOCATION_FUZZ_M: 25,
      ADMIN_UIDS: ['uidA', 'uidB'],
      RENDER: false,
    });
  });

  it('applies safe defaults for optional keys', () => {
    const env = validateEnv({
      NODE_ENV: 'test',
      MONGODB_URI: 'mongodb://127.0.0.1:27017/nearbae',
      FIREBASE_PROJECT_ID: 'nearbae-in',
      WEB_BASE_URL: 'https://nearbae-in.web.app',
    });

    expect(env.PORT).toBe(3000);
    expect(env.LOG_LEVEL).toBe('info');
    expect(env.CORS_ORIGINS).toEqual([]);
    expect(env.ADMIN_UIDS).toEqual([]);
    expect(env.APP_CHECK_ENFORCE).toBe(true);
    expect(env.ENABLE_DEV_ROUTES).toBe(false);
    expect(env.DEFAULT_FEE_SAVED_INR).toBe(30);
  });

  it('defaults a missing NODE_ENV to production (fail closed)', () => {
    const raw = baseEnv();
    delete raw.NODE_ENV;
    expect(validateEnv(raw).NODE_ENV).toBe('production');
  });

  it('strips a trailing slash from WEB_BASE_URL', () => {
    expect(validateEnv(baseEnv({ WEB_BASE_URL: 'https://nearbae-in.web.app/' })).WEB_BASE_URL).toBe(
      'https://nearbae-in.web.app',
    );
  });

  it('does not require the service account under NODE_ENV=test', () => {
    const env = validateEnv(baseEnv({ NODE_ENV: 'test', FIREBASE_SERVICE_ACCOUNT_BASE64: '  ' }));
    expect(env.FIREBASE_SERVICE_ACCOUNT_BASE64).toBeUndefined();
  });

  it.each(['development', 'production'])(
    'requires the service account with NODE_ENV=%s',
    (nodeEnv) => {
      expectRejected(
        baseEnv({ NODE_ENV: nodeEnv, FIREBASE_SERVICE_ACCOUNT_BASE64: undefined }),
        'FIREBASE_SERVICE_ACCOUNT_BASE64 is required',
      );
    },
  );

  it.each([
    ['not base64 JSON', 'not-json'],
    ['JSON without a private key', serviceAccount({ private_key: undefined })],
    ['JSON without a client email', serviceAccount({ client_email: 7 })],
  ])('rejects a service account that is %s', (_label, value) => {
    expectRejected(
      baseEnv({ FIREBASE_SERVICE_ACCOUNT_BASE64: value }),
      'FIREBASE_SERVICE_ACCOUNT_BASE64 must be a base64-encoded Firebase service-account JSON',
    );
  });

  it('rejects a service account from another Firebase project', () => {
    expectRejected(
      baseEnv({ FIREBASE_SERVICE_ACCOUNT_BASE64: serviceAccount({ project_id: 'other-project' }) }),
      'different Firebase project',
    );
  });

  it('treats any non-empty RENDER value as running on Render', () => {
    expect(validateEnv(baseEnv({ RENDER: 'true' })).RENDER).toBe(true);
    expect(validateEnv(baseEnv({ RENDER: '' })).RENDER).toBe(false);
  });

  it('rejects a missing MONGODB_URI', () => {
    const raw = baseEnv();
    delete raw.MONGODB_URI;
    expectRejected(raw, 'MONGODB_URI');
  });

  it('rejects a MONGODB_URI with the wrong scheme without echoing it', () => {
    expectRejected(baseEnv({ MONGODB_URI: 'postgres://user:sup3r-s3cret@host/db' }), 'MONGODB_URI');
  });

  it('rejects an unknown LOG_LEVEL', () => {
    expectRejected(baseEnv({ LOG_LEVEL: 'verbose' }), 'LOG_LEVEL');
  });

  it('rejects an unknown NODE_ENV', () => {
    expectRejected(baseEnv({ NODE_ENV: 'staging' }), 'NODE_ENV');
  });

  it.each(['0', '70000', 'abc'])('rejects PORT=%s', (port) => {
    expectRejected(baseEnv({ PORT: port }), 'PORT');
  });

  it.each(['-1', '1.5', 'thirty'])('rejects DEFAULT_FEE_SAVED_INR=%s', (fee) => {
    expectRejected(baseEnv({ DEFAULT_FEE_SAVED_INR: fee }), 'DEFAULT_FEE_SAVED_INR');
  });

  it.each(['yes', '1', 'TRUE '])('rejects a non-boolean APP_CHECK_ENFORCE=%s', (value) => {
    expectRejected(baseEnv({ APP_CHECK_ENFORCE: value }), 'APP_CHECK_ENFORCE');
  });

  it('CIRCLES_ENABLED defaults to false when unset', () => {
    expect(validateEnv(baseEnv()).CIRCLES_ENABLED).toBe(false);
  });

  it('CIRCLES_ENABLED=true parses to true', () => {
    expect(validateEnv(baseEnv({ CIRCLES_ENABLED: 'true' })).CIRCLES_ENABLED).toBe(true);
  });

  it('INTENT_LOCATION_FUZZ_M defaults to 25 and accepts 0', () => {
    expect(validateEnv(baseEnv()).INTENT_LOCATION_FUZZ_M).toBe(25);
    expect(validateEnv(baseEnv({ INTENT_LOCATION_FUZZ_M: '0' })).INTENT_LOCATION_FUZZ_M).toBe(0);
  });

  it('rejects INTENT_LOCATION_FUZZ_M above 50', () => {
    expectRejected(baseEnv({ INTENT_LOCATION_FUZZ_M: '51' }), 'INTENT_LOCATION_FUZZ_M');
  });

  it('rejects a non-boolean CIRCLES_ENABLED', () => {
    expectRejected(baseEnv({ CIRCLES_ENABLED: 'yes' }), 'CIRCLES_ENABLED');
  });

  it('rejects an invalid WEB_BASE_URL', () => {
    expectRejected(baseEnv({ WEB_BASE_URL: 'nearbae-in.web.app' }), 'WEB_BASE_URL');
  });

  it('rejects an invalid CORS origin', () => {
    expectRejected(baseEnv({ CORS_ORIGINS: 'https://ok.example,not a url' }), 'CORS_ORIGINS');
  });

  it('reports every problem at once', () => {
    let message = '';
    try {
      validateEnv(baseEnv({ LOG_LEVEL: 'loud', PORT: 'x', MONGODB_URI: undefined }));
    } catch (error) {
      message = (error as Error).message;
    }
    expect(message).toContain('LOG_LEVEL');
    expect(message).toContain('PORT');
    expect(message).toContain('MONGODB_URI');
  });

  describe('fail-closed boot rules (ADR 0025)', () => {
    it('refuses ENABLE_DEV_ROUTES=true in production', () => {
      expectRejected(
        baseEnv({ NODE_ENV: 'production', ENABLE_DEV_ROUTES: 'true' }),
        'ENABLE_DEV_ROUTES',
      );
    });

    it('refuses APP_CHECK_ENFORCE=false in production', () => {
      expectRejected(
        baseEnv({ NODE_ENV: 'production', APP_CHECK_ENFORCE: 'false' }),
        'APP_CHECK_ENFORCE',
      );
    });

    it('refuses ENABLE_DEV_ROUTES=true on Render even in development', () => {
      expectRejected(baseEnv({ RENDER: 'true', ENABLE_DEV_ROUTES: 'true' }), 'ENABLE_DEV_ROUTES');
    });

    it('refuses APP_CHECK_ENFORCE=false on Render even in test', () => {
      expectRejected(
        baseEnv({ NODE_ENV: 'test', RENDER: '1', APP_CHECK_ENFORCE: 'false' }),
        'APP_CHECK_ENFORCE',
      );
    });

    it.each(['development', 'test'])(
      'allows dev routes and log-only App Check locally in %s',
      (nodeEnv) => {
        const env = validateEnv(
          baseEnv({ NODE_ENV: nodeEnv, ENABLE_DEV_ROUTES: 'true', APP_CHECK_ENFORCE: 'false' }),
        );
        expect(env.ENABLE_DEV_ROUTES).toBe(true);
        expect(env.APP_CHECK_ENFORCE).toBe(false);
      },
    );

    it('boots in production with the safe values', () => {
      expect(validateEnv(baseEnv({ NODE_ENV: 'production', RENDER: 'true' })).NODE_ENV).toBe(
        'production',
      );
    });
  });
});
