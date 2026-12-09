import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import type { Env } from '../config/env.validation';
import {
  FEATURE_FLAGS,
  LATEST_VERSION,
  MIN_SUPPORTED_VERSION,
  PLATFORM_CONFIGS,
  PRIVACY_VERSION,
  TERMS_VERSION,
} from './app-config.defaults';
import type { AppConfigDto } from './app-config.dto';

@Injectable()
export class AppConfigService {
  private readonly snapshot: AppConfigDto;

  constructor(env: ConfigService<Env, true>) {
    const webBaseUrl = env.get('WEB_BASE_URL', { infer: true });
    this.snapshot = {
      minSupportedVersion: MIN_SUPPORTED_VERSION,
      latestVersion: LATEST_VERSION,
      featureFlags: FEATURE_FLAGS,
      platforms: PLATFORM_CONFIGS,
      defaultFeeSavedInr: env.get('DEFAULT_FEE_SAVED_INR', { infer: true }),
      webBaseUrl,
      legal: {
        termsVersion: TERMS_VERSION,
        privacyVersion: PRIVACY_VERSION,
        termsUrl: `${webBaseUrl}/terms`,
        privacyUrl: `${webBaseUrl}/privacy`,
        deleteAccountUrl: `${webBaseUrl}/delete-account`,
      },
    };
  }

  getConfig(): AppConfigDto {
    return this.snapshot;
  }
}
