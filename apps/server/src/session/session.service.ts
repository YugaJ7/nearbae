import { Injectable } from '@nestjs/common';

import { AppConfigService } from '../app-config/app-config.service';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { NO_ME_CONTEXT, toMe } from '../users/me.mapper';
import { onboardingFlags } from '../users/onboarding';
import { UsersService } from '../users/users.service';
import type { SessionResponseDto } from './session.dto';

/** `POST /v1/auth/session`: provisions the user and reports what onboarding still needs. */
@Injectable()
export class SessionService {
  constructor(
    private readonly users: UsersService,
    private readonly appConfig: AppConfigService,
  ) {}

  async start(identity: VerifiedIdentity): Promise<SessionResponseDto> {
    const { user, isNewUser } = await this.users.startSession(identity);
    const { termsVersion, privacyVersion } = this.appConfig.getConfig().legal;
    // Circles (Phase 3) and intents (Phase 4) do not exist yet: no verified circle, no auto-join.
    const context = NO_ME_CONTEXT;
    return {
      user: toMe(user, context),
      needsOnboarding: onboardingFlags(user, { termsVersion, privacyVersion }, context.verified),
      isNewUser,
      autoJoinedCircleIds: [],
    };
  }
}
