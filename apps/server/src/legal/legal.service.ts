import { HttpStatus, Injectable } from '@nestjs/common';

import type { LegalCurrentDto } from '../app-config/app-config.dto';
import { AppConfigService } from '../app-config/app-config.service';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { MeDto } from '../users/me.dto';
import { NO_ME_CONTEXT, toMe } from '../users/me.mapper';
import { needsLegalAcceptance } from '../users/onboarding';
import { UsersRepository } from '../users/users.repository';
import { UsersService } from '../users/users.service';
import type { LegalAcceptanceRequestDto } from './legal.dto';

/** Serves current legal document versions/URLs and records user legal acceptance. */
@Injectable()
export class LegalService {
  constructor(
    private readonly users: UsersService,
    private readonly repository: UsersRepository,
    private readonly appConfig: AppConfigService,
  ) {}

  /** Returns the current terms and privacy versions and URLs from app configuration. */
  getCurrent(): LegalCurrentDto {
    return this.appConfig.getConfig().legal;
  }

  /**
   * Records acceptance of the current terms/privacy versions and 18+ confirmation for the
   * caller's active account. Idempotent when the current versions were already accepted.
   */
  async accept(identity: VerifiedIdentity, body: LegalAcceptanceRequestDto): Promise<MeDto> {
    const user = await this.users.requireActiveUser(identity);

    if (!body.ageConfirmed) {
      throw new AppException(
        'AGE_CONFIRMATION_REQUIRED',
        'Confirm you are 18 or older',
        HttpStatus.BAD_REQUEST,
      );
    }

    const current = this.getCurrent();
    if (
      body.termsVersion !== current.termsVersion ||
      body.privacyVersion !== current.privacyVersion
    ) {
      throw new AppException(
        'LEGAL_VERSION_OUTDATED',
        'Terms or privacy version is outdated',
        HttpStatus.CONFLICT,
        {
          termsVersion: current.termsVersion,
          privacyVersion: current.privacyVersion,
        },
      );
    }

    if (!needsLegalAcceptance(user, current)) {
      return toMe(user, NO_ME_CONTEXT);
    }

    const now = new Date();
    const updated = await this.repository.recordLegalAcceptance(user._id, {
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
      acceptedAt: now,
      ageConfirmedAt: now,
    });
    if (updated === null) {
      await this.users.requireActiveUser(identity);
      throw new AppException(
        'INTERNAL_ERROR',
        'Failed to record legal acceptance',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }

    return toMe(updated, NO_ME_CONTEXT);
  }
}
