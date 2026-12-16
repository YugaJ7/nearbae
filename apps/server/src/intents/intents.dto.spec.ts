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
      mode: 'need_item',
      platform: 'blinkit',
      itemName: '  Amul milk 500 ml  ',
      amountInr: 34,
      radiusM: 50,
      location: { lat: 28.6331, lng: 77.4465 },
      landmark: '  Block C lobby  ',
    };

    it('accepts a valid request and trims string fields', async () => {
      const { dto, errors } = await validateAs(IntentCreateRequestDto, valid);
      expect(errors).toHaveLength(0);
      expect(dto.itemName).toBe('Amul milk 500 ml');
      expect(dto.landmark).toBe('Block C lobby');
    });

    it('accepts optional pricing fields when valid', async () => {
      const { errors } = await validateAs(IntentCreateRequestDto, {
        ...valid,
        mode: 'ordering',
        cartValueInr: 150,
        freeDeliveryThresholdInr: 199,
        deliveryFeeInr: 30,
      });
      expect(errors).toHaveLength(0);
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

    it('rejects unknown fields and blank itemName', async () => {
      const extra = await validateAs(IntentCreateRequestDto, { ...valid, womenOnly: true });
      expect(extra.errors.length).toBeGreaterThan(0);

      const blank = await validateAs(IntentCreateRequestDto, { ...valid, itemName: '   ' });
      expect(blank.errors.length).toBeGreaterThan(0);
    });

    it('rejects non-integer or out-of-bounds amountInr', async () => {
      const decimal = await validateAs(IntentCreateRequestDto, { ...valid, amountInr: 34.5 });
      expect(decimal.errors.length).toBeGreaterThan(0);

      const tooHigh = await validateAs(IntentCreateRequestDto, { ...valid, amountInr: 5001 });
      expect(tooHigh.errors.length).toBeGreaterThan(0);
    });
  });

  describe('IntentUpdateRequestDto', () => {
    it('accepts partial updates including null to clear threshold or fee', async () => {
      const { dto, errors } = await validateAs(IntentUpdateRequestDto, {
        itemName: '  Amul milk 1 L  ',
        amountInr: 68,
        radiusM: 100,
        freeDeliveryThresholdInr: null,
        deliveryFeeInr: null,
      });
      expect(errors).toHaveLength(0);
      expect(dto.itemName).toBe('Amul milk 1 L');
      expect(dto.freeDeliveryThresholdInr).toBeNull();
      expect(dto.deliveryFeeInr).toBeNull();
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
