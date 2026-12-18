import { Types } from 'mongoose';

import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { User } from '../users/user.schema';
import type { UsersService } from '../users/users.service';
import type { DevicesRepository } from './devices.repository';
import { DevicesService, MAX_DEVICES_PER_USER } from './devices.service';

const identity: VerifiedIdentity = {
  uid: 'uid-1',
  email: 'a@example.com',
  emailVerified: true,
  signInProvider: 'google.com',
  adminClaim: false,
};

function makeUser(): User {
  return { _id: new Types.ObjectId(), status: 'active' } as unknown as User;
}

describe('DevicesService', () => {
  it('register resolves active user and upserts the device token', async () => {
    const user = makeUser();
    const requireActiveUser = jest.fn().mockResolvedValue(user);
    const upsert = jest.fn().mockResolvedValue(undefined);
    const keepNewest = jest.fn().mockResolvedValue(0);
    const service = new DevicesService(
      { requireActiveUser } as unknown as UsersService,
      { upsert, keepNewest } as unknown as DevicesRepository,
    );

    const dto = { token: 'fcm-1', platform: 'android' as const, appVersion: '1.0.0' };
    await service.register(identity, dto);

    expect(requireActiveUser).toHaveBeenCalledWith(identity);
    expect(upsert).toHaveBeenCalledWith(user._id, dto, expect.any(Date));
    expect(keepNewest).toHaveBeenCalledWith(user._id, MAX_DEVICES_PER_USER);
  });

  it('unregister resolves active user and removes only that user token', async () => {
    const user = makeUser();
    const requireActiveUser = jest.fn().mockResolvedValue(user);
    const remove = jest.fn().mockResolvedValue(true);
    const service = new DevicesService(
      { requireActiveUser } as unknown as UsersService,
      { remove } as unknown as DevicesRepository,
    );

    await service.unregister(identity, { token: 'fcm-1' });

    expect(requireActiveUser).toHaveBeenCalledWith(identity);
    expect(remove).toHaveBeenCalledWith(user._id, 'fcm-1');
  });
});
