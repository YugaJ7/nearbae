import 'reflect-metadata';
import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

import { CircleCreateRequestDto, JoinCircleRequestDto, SearchCirclesQueryDto } from './circles.dto';

async function validateAs<T extends object>(cls: new () => T, payload: Record<string, unknown>) {
  const dto = plainToInstance(cls, payload);
  const errors = await validate(dto, { whitelist: true, forbidNonWhitelisted: true });
  return { dto, errors };
}

describe('circles DTOs', () => {
  describe('CircleCreateRequestDto', () => {
    const valid = {
      name: '  Sunrise Girls PG  ',
      type: 'pg',
      city: '  Ghaziabad ',
      location: { lat: 28.6331, lng: 77.4465 },
      landmark: '  Near ABES gate 2  ',
    };

    it('accepts a valid request and trims string fields', async () => {
      const { dto, errors } = await validateAs(CircleCreateRequestDto, valid);
      expect(errors).toHaveLength(0);
      expect(dto.name).toBe('Sunrise Girls PG');
      expect(dto.city).toBe('Ghaziabad');
      expect(dto.landmark).toBe('Near ABES gate 2');
    });

    it('rejects out-of-range coordinates', async () => {
      const badLat = await validateAs(CircleCreateRequestDto, {
        ...valid,
        location: { lat: 95, lng: 77.4465 },
      });
      expect(badLat.errors.length).toBeGreaterThan(0);

      const badLng = await validateAs(CircleCreateRequestDto, {
        ...valid,
        location: { lat: 28.6331, lng: 200 },
      });
      expect(badLng.errors.length).toBeGreaterThan(0);
    });

    it('rejects unknown fields such as emailDomains', async () => {
      const { errors } = await validateAs(CircleCreateRequestDto, {
        ...valid,
        emailDomains: ['abes.ac.in'],
      });
      expect(errors.length).toBeGreaterThan(0);
    });

    it('rejects womenOnly as an unknown field', async () => {
      const { errors } = await validateAs(CircleCreateRequestDto, {
        ...valid,
        womenOnly: true,
      });
      expect(errors.length).toBeGreaterThan(0);
      expect(errors[0]?.property).toBe('womenOnly');
    });

    it('rejects invalid circle type and too-short name', async () => {
      const badType = await validateAs(CircleCreateRequestDto, { ...valid, type: 'mall' });
      expect(badType.errors.length).toBeGreaterThan(0);

      const shortName = await validateAs(CircleCreateRequestDto, { ...valid, name: 'A' });
      expect(shortName.errors.length).toBeGreaterThan(0);
    });
  });

  describe('JoinCircleRequestDto', () => {
    it('trims and accepts non-empty code', async () => {
      const { dto, errors } = await validateAs(JoinCircleRequestDto, { code: '  7kq2m9xr  ' });
      expect(errors).toHaveLength(0);
      expect(dto.code).toBe('7kq2m9xr');
    });

    it('rejects blank code', async () => {
      const { errors } = await validateAs(JoinCircleRequestDto, { code: '   ' });
      expect(errors.length).toBeGreaterThan(0);
    });
  });

  describe('SearchCirclesQueryDto', () => {
    it('accepts empty query, valid near, and coerces limit', async () => {
      const empty = await validateAs(SearchCirclesQueryDto, {});
      expect(empty.errors).toHaveLength(0);

      const full = await validateAs(SearchCirclesQueryDto, {
        query: '  ABES ',
        near: '28.6331,77.4465',
        limit: '15',
      });
      expect(full.errors).toHaveLength(0);
      expect(full.dto.query).toBe('ABES');
      expect(full.dto.limit).toBe(15);
    });

    it('rejects malformed near or limit > 50', async () => {
      const badNear = await validateAs(SearchCirclesQueryDto, { near: 'not-coords' });
      expect(badNear.errors.length).toBeGreaterThan(0);

      const badLimit = await validateAs(SearchCirclesQueryDto, { limit: '100' });
      expect(badLimit.errors.length).toBeGreaterThan(0);
    });
  });
});
