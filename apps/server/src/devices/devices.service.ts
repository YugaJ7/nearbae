import { Injectable } from '@nestjs/common';

import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { UsersService } from '../users/users.service';
import type { RegisterDeviceRequestDto, UnregisterDeviceRequestDto } from './devices.dto';
import { DevicesRepository } from './devices.repository';

/** A user keeps at most this many devices; older ones are dropped (threat model T13n). */
export const MAX_DEVICES_PER_USER = 10;

/** Registers and unregisters FCM device tokens for the signed-in user. */
@Injectable()
export class DevicesService {
  constructor(
    private readonly users: UsersService,
    private readonly repository: DevicesRepository,
  ) {}

  async register(identity: VerifiedIdentity, dto: RegisterDeviceRequestDto): Promise<void> {
    const user = await this.users.requireActiveUser(identity);
    await this.repository.upsert(user._id, dto, new Date());
    await this.repository.keepNewest(user._id, MAX_DEVICES_PER_USER);
  }

  async unregister(identity: VerifiedIdentity, dto: UnregisterDeviceRequestDto): Promise<void> {
    const user = await this.users.requireActiveUser(identity);
    await this.repository.remove(user._id, dto.token);
  }
}
