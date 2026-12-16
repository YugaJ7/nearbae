import { HttpStatus, Injectable } from '@nestjs/common';

import { AppConfigService } from '../app-config/app-config.service';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { onboardingFlags } from './onboarding';
import type { User } from './user.schema';
import { UsersService } from './users.service';

/**
 * Onboarding gate (OpenAPI "Onboarding gate", ADR 0028, ADR 0031 #1): routes not marked
 * `x-onboarding: allowed` need the current terms + privacy accepted and a complete profile.
 * v1 has no circle requirement.
 */
@Injectable()
export class OnboardingGate {
  constructor(
    private readonly users: UsersService,
    private readonly appConfig: AppConfigService,
  ) {}

  /** Active user only (for routes that stay allowed, such as stopping an intent). */
  requireActiveUser(identity: VerifiedIdentity): Promise<User> {
    return this.users.requireActiveUser(identity);
  }

  /** Active user who finished onboarding, else 403 `LEGAL_ACCEPTANCE_REQUIRED` / `ONBOARDING_INCOMPLETE`. */
  async requireOnboardedUser(identity: VerifiedIdentity): Promise<User> {
    const user = await this.users.requireActiveUser(identity);
    const flags = onboardingFlags(user, this.appConfig.getConfig().legal, true);
    if (flags.legal) {
      throw new AppException(
        'LEGAL_ACCEPTANCE_REQUIRED',
        'Accept the current terms and privacy policy first',
        HttpStatus.FORBIDDEN,
      );
    }
    if (flags.profile) {
      throw new AppException(
        'ONBOARDING_INCOMPLETE',
        'Finish your profile first',
        HttpStatus.FORBIDDEN,
      );
    }
    return user;
  }
}
