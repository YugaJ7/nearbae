import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { AppConfigService } from '../app-config/app-config.service';
import { CirclesService } from '../circles/circles.service';
import type { Env } from '../config/env.validation';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { type MeContext, toMe } from '../users/me.mapper';
import { onboardingFlags } from '../users/onboarding';
import { UsersService } from '../users/users.service';
import type { SessionResponseDto } from './session.dto';

/** `POST /v1/auth/session`: provisions the user and reports what onboarding still needs. */
@Injectable()
export class SessionService {
  constructor(
    private readonly users: UsersService,
    private readonly appConfig: AppConfigService,
    private readonly circles: CirclesService,
    private readonly config: ConfigService<Env, true>,
  ) {}

  async start(identity: VerifiedIdentity): Promise<SessionResponseDto> {
    const { user, isNewUser } = await this.users.startSession(identity);
    const { termsVersion, privacyVersion } = this.appConfig.getConfig().legal;
    const circlesEnabled = this.config.get('CIRCLES_ENABLED', { infer: true });

    if (!circlesEnabled) {
      const context: MeContext = { verified: false, activeIntentId: null };
      const flags = onboardingFlags(user, { termsVersion, privacyVersion }, context.verified);
      return {
        user: toMe(user, context),
        needsOnboarding: { ...flags, circle: false },
        isNewUser,
        autoJoinedCircleIds: [],
      };
    }

    // ADR 0030 #7: auto-join circles listing the verified email domain on every sign-in.
    const autoJoinedCircleIds = await this.circles.autoJoinByEmail(user, identity);
    const verified = (await this.circles.countMemberships(user._id)) > 0;
    // Intents arrive in Phase 4.
    const context: MeContext = { verified, activeIntentId: null };
    return {
      user: toMe(user, context),
      needsOnboarding: onboardingFlags(user, { termsVersion, privacyVersion }, context.verified),
      isNewUser,
      autoJoinedCircleIds,
    };
  }
}
