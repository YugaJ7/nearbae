/**
 * Runs before each e2e test file is loaded (jest `setupFiles`). ConfigModule validates the env
 * when AppModule is imported, so these must be in place first. Safe, fake values only; the local
 * apps/server/.env is never read under NODE_ENV=test.
 */
delete process.env.RENDER;
Object.assign(process.env, {
  NODE_ENV: 'test',
  LOG_LEVEL: 'silent',
  FIREBASE_PROJECT_ID: 'nearbae-in',
  CORS_ORIGINS: 'https://nearbae-in.web.app',
  WEB_BASE_URL: 'https://nearbae-in.web.app',
  APP_CHECK_ENFORCE: 'true',
  ENABLE_DEV_ROUTES: 'false',
  CIRCLES_ENABLED: 'true',
  // Exact positions keep distance assertions deterministic; fuzz is unit-tested.
  INTENT_LOCATION_FUZZ_M: '0',
  DEFAULT_FEE_SAVED_INR: '30',
  ADMIN_UIDS: '',
});
