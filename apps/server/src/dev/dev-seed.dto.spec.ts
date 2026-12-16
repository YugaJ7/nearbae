import { ValidationPipe } from '@nestjs/common';

import { validationExceptionFactory } from '../common/errors/validation-exception.factory';
import { DevSeedRequestDto } from './dev-seed.dto';

describe('DevSeedRequestDto', () => {
  const pipe = new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
    exceptionFactory: validationExceptionFactory,
  });

  async function validate(body: unknown): Promise<DevSeedRequestDto> {
    return pipe.transform(body, {
      type: 'body',
      metatype: DevSeedRequestDto,
    }) as Promise<DevSeedRequestDto>;
  }

  it('accepts valid count 1 and 30 with optional fields', async () => {
    const minCount = await validate({ lat: 28.6331, lng: 77.4465, count: 1 });
    expect(minCount.count).toBe(1);

    const maxCount = await validate({
      lat: -90,
      lng: 180,
      count: 30,
      radiusM: 200,
      platforms: ['blinkit', 'zepto'],
      autoRespond: { enabled: true, minDelayS: 5, maxDelayS: 40, acceptRatio: 0.6 },
    });
    expect(maxCount.count).toBe(30);
    expect(maxCount.radiusM).toBe(200);
  });

  it.each([0, 31, 1.5])('rejects invalid count %p', async (count) => {
    await expect(validate({ lat: 28.6331, lng: 77.4465, count })).rejects.toThrow();
  });

  it.each([91, -91])('rejects out-of-range lat %p', async (lat) => {
    await expect(validate({ lat, lng: 77.4465, count: 5 })).rejects.toThrow();
  });

  it.each([-181, 181])('rejects out-of-range lng %p', async (lng) => {
    await expect(validate({ lat: 28.6331, lng, count: 5 })).rejects.toThrow();
  });

  it('rejects unknown fields and invalid radiusM', async () => {
    await expect(
      validate({ lat: 28.6331, lng: 77.4465, count: 5, extra: 'nope' }),
    ).rejects.toThrow();
    await expect(
      validate({ lat: 28.6331, lng: 77.4465, count: 5, radiusM: 150 }),
    ).rejects.toThrow();
  });
});
