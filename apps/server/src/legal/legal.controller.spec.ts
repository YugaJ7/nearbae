import type { LegalCurrentDto } from '../app-config/app-config.dto';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { MeDto } from '../users/me.dto';
import { LegalAcceptanceController } from './legal-acceptance.controller';
import { LegalController } from './legal.controller';
import type { LegalAcceptanceRequestDto } from './legal.dto';
import type { LegalService } from './legal.service';

describe('LegalController', () => {
  it('delegates getCurrent to LegalService', () => {
    const current = {
      termsVersion: '1',
      termsUrl: 'https://example.com/terms',
      privacyVersion: '1',
      privacyUrl: 'https://example.com/privacy',
    } as LegalCurrentDto;
    const getCurrent = jest.fn(() => current);
    const service = { getCurrent } as unknown as LegalService;

    const controller = new LegalController(service);
    expect(controller.getCurrent()).toBe(current);
    expect(getCurrent).toHaveBeenCalledTimes(1);
  });
});

describe('LegalAcceptanceController', () => {
  it('delegates acceptLegal to LegalService', async () => {
    const identity = {
      uid: 'uid-1',
      email: 'a@example.com',
      emailVerified: true,
    } as VerifiedIdentity;
    const body: LegalAcceptanceRequestDto = {
      termsVersion: '1',
      privacyVersion: '1',
      ageConfirmed: true,
    };
    const me = { id: 'u1' } as unknown as MeDto;
    const accept = jest.fn().mockResolvedValue(me);
    const service = { accept } as unknown as LegalService;

    const controller = new LegalAcceptanceController(service);
    await expect(controller.acceptLegal(identity, body)).resolves.toBe(me);
    expect(accept).toHaveBeenCalledWith(identity, body);
  });
});
