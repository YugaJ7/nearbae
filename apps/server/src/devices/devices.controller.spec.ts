import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { DevicesController } from './devices.controller';
import { RegisterDeviceRequestDto, UnregisterDeviceRequestDto } from './devices.dto';
import type { DevicesService } from './devices.service';

const identity: VerifiedIdentity = {
  uid: 'uid-1',
  email: 'a@example.com',
  emailVerified: true,
  signInProvider: 'google.com',
  adminClaim: false,
};

describe('DevicesController', () => {
  it('registerDevice delegates to DevicesService.register', async () => {
    const register = jest.fn().mockResolvedValue(undefined);
    const controller = new DevicesController({ register } as unknown as DevicesService);
    const body = { token: 'fcm-1', platform: 'android' as const, appVersion: '1.0.0' };

    await controller.registerDevice(identity, body);

    expect(register).toHaveBeenCalledWith(identity, body);
  });

  it('unregisterDevice delegates to DevicesService.unregister', async () => {
    const unregister = jest.fn().mockResolvedValue(undefined);
    const controller = new DevicesController({ unregister } as unknown as DevicesService);
    const body = { token: 'fcm-1' };

    await controller.unregisterDevice(identity, body);

    expect(unregister).toHaveBeenCalledWith(identity, body);
  });

  describe('DTO validation', () => {
    it('accepts valid RegisterDeviceRequestDto and rejects invalid platform/appVersion/token', async () => {
      const valid = plainToInstance(RegisterDeviceRequestDto, {
        token: 'fcm-abc',
        platform: 'ios',
        appVersion: '1.0.0',
      });
      await expect(validate(valid)).resolves.toHaveLength(0);

      const invalid = plainToInstance(RegisterDeviceRequestDto, {
        token: '',
        platform: 'web',
        appVersion: '1.0',
      });
      const errors = await validate(invalid);
      expect(errors.map((e) => e.property).sort()).toEqual(['appVersion', 'platform', 'token']);
    });

    it('accepts valid UnregisterDeviceRequestDto and rejects empty token', async () => {
      const valid = plainToInstance(UnregisterDeviceRequestDto, { token: 'fcm-abc' });
      await expect(validate(valid)).resolves.toHaveLength(0);

      const invalid = plainToInstance(UnregisterDeviceRequestDto, { token: '' });
      const errors = await validate(invalid);
      expect(errors.map((e) => e.property)).toEqual(['token']);
    });
  });
});
