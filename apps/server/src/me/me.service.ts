import { HttpStatus, Injectable } from '@nestjs/common';

import { AppConfigService } from '../app-config/app-config.service';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { MeDto } from '../users/me.dto';
import { NO_ME_CONTEXT, toMe } from '../users/me.mapper';
import { needsLegalAcceptance } from '../users/onboarding';
import { UPI_ID_MAX_LENGTH, UPI_ID_PATTERN } from '../users/user.constants';
import { type ProfileSet, type ProfileUnsetKey, UsersRepository } from '../users/users.repository';
import { UsersService } from '../users/users.service';
import type { UpdateMeRequestDto } from './update-me.dto';

/** Reads and updates the signed-in caller's private profile (`GET` / `PATCH /v1/me`). */
@Injectable()
export class MeService {
  constructor(
    private readonly users: UsersService,
    private readonly repository: UsersRepository,
    private readonly appConfig: AppConfigService,
  ) {}

  /** Returns the caller's private profile (`GET /v1/me`). */
  async get(identity: VerifiedIdentity): Promise<MeDto> {
    return toMe(await this.users.requireActiveUser(identity), NO_ME_CONTEXT);
  }

  /** Updates the caller's name, avatar, gender, or UPI ID (`PATCH /v1/me`). */
  async update(identity: VerifiedIdentity, dto: UpdateMeRequestDto): Promise<MeDto> {
    const user = await this.users.requireActiveUser(identity);
    // Consent before data (ADR 0028 item 5, DPDP): no gender or UPI ID before the current terms.
    if (needsLegalAcceptance(user, this.appConfig.getConfig().legal)) {
      throw new AppException(
        'LEGAL_ACCEPTANCE_REQUIRED',
        'Accept the current terms and privacy policy first',
        HttpStatus.FORBIDDEN,
      );
    }

    if (
      dto.name === undefined &&
      dto.avatar === undefined &&
      dto.gender === undefined &&
      dto.upiId === undefined
    ) {
      throw new AppException(
        'VALIDATION_FAILED',
        'Provide at least one field',
        HttpStatus.BAD_REQUEST,
        { fields: {} },
      );
    }

    if (
      typeof dto.upiId === 'string' &&
      (dto.upiId.length > UPI_ID_MAX_LENGTH || !UPI_ID_PATTERN.test(dto.upiId))
    ) {
      throw new AppException('INVALID_UPI_ID', 'Invalid UPI ID', HttpStatus.BAD_REQUEST);
    }

    const set: ProfileSet = {
      ...(dto.name !== undefined ? { name: dto.name } : {}),
      ...(dto.gender !== undefined ? { gender: dto.gender } : {}),
      ...(dto.gender !== undefined && dto.gender !== 'female'
        ? { 'settings.womenOnlyRadar': false as const }
        : {}),
      ...(dto.avatar !== undefined
        ? { avatar: { type: dto.avatar.type, value: dto.avatar.value } }
        : {}),
      ...(typeof dto.upiId === 'string' ? { upiId: dto.upiId } : {}),
    };
    const unset: ProfileUnsetKey[] = dto.upiId === null ? ['upiId'] : [];

    const updated = await this.repository.updateProfile(user._id, set, unset);
    if (updated === null) {
      await this.users.requireActiveUser(identity);
      throw new AppException(
        'INTERNAL_ERROR',
        'Failed to update profile',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }

    return toMe(updated, NO_ME_CONTEXT);
  }
}
