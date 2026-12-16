/** End-to-end tests: every *.e2e-spec.ts file under test (MongoDB from mongodb-memory-server). */
module.exports = {
  moduleFileExtensions: ['js', 'json', 'ts'],
  rootDir: '.',
  testRegex: String.raw`\.e2e-spec\.ts$`,
  transform: { [String.raw`^.+\.ts$`]: 'ts-jest' },
  testEnvironment: 'node',
  globalSetup: '<rootDir>/support/global-setup.ts',
  globalTeardown: '<rootDir>/support/global-teardown.ts',
  setupFiles: ['<rootDir>/support/test-env.ts'],
  testTimeout: 120000,
  // Suites share one in-memory DB and wipe collections in beforeEach: run them one at a time.
  maxWorkers: 1,
};
