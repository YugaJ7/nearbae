import { join } from 'node:path';

import { readAppVersion } from './app-version';

describe('readAppVersion', () => {
  it('reads the server package version', () => {
    expect(readAppVersion()).toMatch(/^\d+\.\d+\.\d+/);
  });

  it('falls back to 0.0.0 when package.json is missing', () => {
    expect(readAppVersion(join(__dirname, 'missing.json'))).toBe('0.0.0');
  });
});
