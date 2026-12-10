import 'reflect-metadata';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { AVATAR_COLOR_IDS, GENDERS, NAME_MAX_LENGTH } from '../users/user.constants';
import { UpdateMeRequestDto } from './update-me.dto';

async function validateDto(payload: Record<string, unknown>) {
  const dto = plainToInstance(UpdateMeRequestDto, payload);
  const errors = await validate(dto, { whitelist: true, forbidNonWhitelisted: true });
  return { dto, errors };
}

describe('UpdateMeRequestDto', () => {
  it('trims name and accepts valid lengths up to NAME_MAX_LENGTH', async () => {
    const trimmed = await validateDto({ name: '  Aditi  ' });
    expect(trimmed.errors).toHaveLength(0);
    expect(trimmed.dto.name).toBe('Aditi');

    const maxLen = await validateDto({ name: 'a'.repeat(NAME_MAX_LENGTH) });
    expect(maxLen.errors).toHaveLength(0);
  });

  it('rejects whitespace-only name and names longer than NAME_MAX_LENGTH', async () => {
    const blank = await validateDto({ name: '   ' });
    expect(blank.errors.length).toBeGreaterThan(0);

    const tooLong = await validateDto({ name: 'a'.repeat(NAME_MAX_LENGTH + 1) });
    expect(tooLong.errors.length).toBeGreaterThan(0);
  });

  it('rejects preset avatar and unknown avatar colour ids', async () => {
    const preset = await validateDto({ avatar: { type: 'preset', value: 'fox' } });
    expect(preset.errors.length).toBeGreaterThan(0);

    const badColor = await validateDto({ avatar: { type: 'initial', value: 'purple' } });
    expect(badColor.errors.length).toBeGreaterThan(0);
  });

  it('accepts each of the 5 AVATAR_COLOR_IDS', async () => {
    for (const color of AVATAR_COLOR_IDS) {
      const { errors } = await validateDto({ avatar: { type: 'initial', value: color } });
      expect(errors).toHaveLength(0);
    }
  });

  it('rejects invalid gender and accepts all 4 GENDERS', async () => {
    const invalid = await validateDto({ gender: 'x' });
    expect(invalid.errors.length).toBeGreaterThan(0);

    for (const gender of GENDERS) {
      const { errors } = await validateDto({ gender });
      expect(errors).toHaveLength(0);
    }
  });

  it('accepts upiId: null and rejects non-string upiId', async () => {
    const cleared = await validateDto({ upiId: null });
    expect(cleared.errors).toHaveLength(0);

    const numeric = await validateDto({ upiId: 5 });
    expect(numeric.errors.length).toBeGreaterThan(0);
  });

  it('rejects unknown properties', async () => {
    const { errors } = await validateDto({ email: 'x@y.z' });
    expect(errors.length).toBeGreaterThan(0);
  });
});
