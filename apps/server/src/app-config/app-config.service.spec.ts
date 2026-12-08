import { ConfigService } from '@nestjs/config';

import type { Env } from '../config/env.validation';
import { AppConfigService } from './app-config.service';

function serviceWith(values: Record<string, unknown>): AppConfigService {
  return new AppConfigService(new ConfigService(values) as unknown as ConfigService<Env, true>);
}

describe('AppConfigService', () => {
  it('builds legal URLs and fees from the environment', () => {
    const config = serviceWith({
      WEB_BASE_URL: 'https://example.test',
      DEFAULT_FEE_SAVED_INR: 45,
    }).getConfig();

    expect(config.webBaseUrl).toBe('https://example.test');
    expect(config.defaultFeeSavedInr).toBe(45);
    expect(config.legal).toEqual({
      termsVersion: '1.0',
      privacyVersion: '1.0',
      termsUrl: 'https://example.test/terms',
      privacyUrl: 'https://example.test/privacy',
      deleteAccountUrl: 'https://example.test/delete-account',
    });
  });

  it('lists every platform once, as text labels', () => {
    const { platforms } = serviceWith({ WEB_BASE_URL: 'https://x.test' }).getConfig();
    const ids = platforms.map((platform) => platform.id);

    expect(ids).toEqual([
      'blinkit',
      'zepto',
      'swiggy_instamart',
      'flipkart_minutes',
      'bigbasket',
      'amazon_now',
    ]);
    expect(platforms.every((platform) => platform.label.length > 0)).toBe(true);
  });
});
