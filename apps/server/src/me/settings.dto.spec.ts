import 'reflect-metadata';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { THEME_PREFERENCES } from '../users/user.constants';
import { ReplaceSettingsRequestDto } from './settings.dto';

function validPayload(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    notifications: {
      nearby_orders: true,
      requests: false,
      order_updates: true,
      order_runs: false,
      messages: true,
    },
    theme: 'dark',
    ...overrides,
  };
}

async function validateDto(payload: Record<string, unknown>) {
  const dto = plainToInstance(ReplaceSettingsRequestDto, payload);
  const errors = await validate(dto, { whitelist: true, forbidNonWhitelisted: true });
  return { dto, errors };
}

describe('ReplaceSettingsRequestDto', () => {
  it('accepts a valid settings payload for every ThemePreference', async () => {
    for (const theme of THEME_PREFERENCES) {
      const { errors } = await validateDto(validPayload({ theme }));
      expect(errors).toHaveLength(0);
    }
  });

  it('rejects unknown top-level and nested properties', async () => {
    const topLevel = await validateDto(validPayload({ extra: true }));
    expect(topLevel.errors.length).toBeGreaterThan(0);

    const nested = await validateDto(
      validPayload({
        notifications: {
          nearby_orders: true,
          requests: true,
          order_updates: true,
          order_runs: true,
          messages: true,
          promo: false,
        },
      }),
    );
    expect(nested.errors.length).toBeGreaterThan(0);
  });

  it('rejects missing or non-boolean notification flags', async () => {
    const missingFlag = await validateDto(
      validPayload({
        notifications: {
          nearby_orders: true,
          requests: true,
          order_updates: true,
          order_runs: true,
        },
      }),
    );
    expect(missingFlag.errors.length).toBeGreaterThan(0);

    const nonBoolean = await validateDto(
      validPayload({
        notifications: {
          nearby_orders: 'yes',
          requests: true,
          order_updates: true,
          order_runs: true,
          messages: true,
        },
      }),
    );
    expect(nonBoolean.errors.length).toBeGreaterThan(0);
  });

  it('rejects invalid theme, missing fields, and non-object notifications', async () => {
    const badTheme = await validateDto(validPayload({ theme: 'sepia' }));
    expect(badTheme.errors.length).toBeGreaterThan(0);

    const nonObject = await validateDto(validPayload({ notifications: null }));
    expect(nonObject.errors.length).toBeGreaterThan(0);

    const missing = await validateDto({});
    expect(missing.errors.length).toBeGreaterThan(0);
  });

  it('rejects removed womenOnlyRadar and verifiedOnly properties', async () => {
    const withWomenOnly = await validateDto(validPayload({ womenOnlyRadar: false }));
    expect(withWomenOnly.errors.length).toBeGreaterThan(0);

    const withVerifiedOnly = await validateDto(validPayload({ verifiedOnly: true }));
    expect(withVerifiedOnly.errors.length).toBeGreaterThan(0);
  });
});
