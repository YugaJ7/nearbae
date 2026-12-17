import 'reflect-metadata';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { IntentCreateRequestDto, IntentUpdateRequestDto } from './intents.dto';

async function validateAs<T extends object>(cls: new () => T, payload: Record<string, unknown>) {
  const dto = plainToInstance(cls, payload);
  const errors = await validate(dto, { whitelist: true, forbidNonWhitelisted: true });
  return { dto, errors };
}

describe('intents DTOs', () => {
  describe('IntentCreateRequestDto', () => {
    const valid = {
      platform: 'blinkit',
      cartValueInr: 80,
      freeDeliveryGapInr: 119,
      radiusM: 50,
      location: { lat: 28.6331, lng: 77.4465 },
      landmark: '  Block C lobby  ',
    };

    it('accepts a valid request and trims the landmark', async () => {
      const { dto, errors } = await validateAs(IntentCreateRequestDto, valid);
      expect(errors).toHaveLength(0);
      expect(dto.landmark).toBe('Block C lobby');
    });

    it('accepts a zero gap (cart already free delivery)', async () => {
      const { errors } = await validateAs(IntentCreateRequestDto, {
        ...valid,
        freeDeliveryGapInr: 0,
      });
      expect(errors).toHaveLength(0);
    });

    it('requires cart value and gap', async () => {
      const noCart = { ...valid, cartValueInr: undefined };
      expect((await validateAs(IntentCreateRequestDto, noCart)).errors.length).toBeGreaterThan(0);
      const noGap = { ...valid, freeDeliveryGapInr: undefined };
      expect((await validateAs(IntentCreateRequestDto, noGap)).errors.length).toBeGreaterThan(0);
    });

    it('rejects invalid radiusM values not in {50, 100, 200, 500}', async () => {
      const { errors } = await validateAs(IntentCreateRequestDto, { ...valid, radiusM: 150 });
      expect(errors.length).toBeGreaterThan(0);
    });

    it('rejects out-of-range coordinates', async () => {
      const badLat = await validateAs(IntentCreateRequestDto, {
        ...valid,
        location: { lat: 95, lng: 77.4465 },
      });
      expect(badLat.errors.length).toBeGreaterThan(0);

      const badLng = await validateAs(IntentCreateRequestDto, {
        ...valid,
        location: { lat: 28.6331, lng: 200 },
      });
      expect(badLng.errors.length).toBeGreaterThan(0);
    });

    it('rejects removed fields (mode, itemName, amountInr) and unknown fields', async () => {
      for (const extra of [
        { womenOnly: true },
        { mode: 'ordering' },
        { itemName: 'Milk' },
        { amountInr: 34 },
        { deliveryFeeInr: 30 },
        { freeDeliveryThresholdInr: 199 },
      ]) {
        const { errors } = await validateAs(IntentCreateRequestDto, { ...valid, ...extra });
        expect(errors.length).toBeGreaterThan(0);
      }
    });

    it('rejects non-integer or out-of-bounds cart and gap', async () => {
      for (const bad of [
        { cartValueInr: 34.5 },
        { cartValueInr: 0 },
        { cartValueInr: 20001 },
        { freeDeliveryGapInr: -1 },
        { freeDeliveryGapInr: 2001 },
        { freeDeliveryGapInr: 9.5 },
      ]) {
        const { errors } = await validateAs(IntentCreateRequestDto, { ...valid, ...bad });
        expect(errors.length).toBeGreaterThan(0);
      }
    });
  });

  describe('IntentUpdateRequestDto', () => {
    it('accepts partial cart, gap and radius updates', async () => {
      const { dto, errors } = await validateAs(IntentUpdateRequestDto, {
        cartValueInr: 120,
        freeDeliveryGapInr: 79,
        radiusM: 100,
      });
      expect(errors).toHaveLength(0);
      expect(dto.cartValueInr).toBe(120);
      expect(dto.freeDeliveryGapInr).toBe(79);
    });

    it('rejects an out-of-range gap update', async () => {
      const { errors } = await validateAs(IntentUpdateRequestDto, { freeDeliveryGapInr: 2001 });
      expect(errors.length).toBeGreaterThan(0);
    });

    it('rejects invalid radiusM and unknown fields', async () => {
      const badRadius = await validateAs(IntentUpdateRequestDto, { radiusM: 300 });
      expect(badRadius.errors.length).toBeGreaterThan(0);

      const extra = await validateAs(IntentUpdateRequestDto, { mode: 'ordering' });
      expect(extra.errors.length).toBeGreaterThan(0);
    });

    it('accepts location update with valid coordinates', async () => {
      const { errors } = await validateAs(IntentUpdateRequestDto, {
        location: { lat: 28.6331, lng: 77.4465 },
      });
      expect(errors).toHaveLength(0);
    });
  });
});
