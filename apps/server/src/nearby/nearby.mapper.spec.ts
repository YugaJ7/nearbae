import { Types } from 'mongoose';

import type { Intent } from '../intents/intent.schema';
import {
  computeFreeDeliveryGapInr,
  toNearbyPersonDto,
  toPublicUserDto,
  type NearbyAuthor,
} from './nearby.mapper';
import type { VisibleIntent } from './visibility/nearby-visibility.service';

describe('nearby.mapper', () => {
  describe('computeFreeDeliveryGapInr', () => {
    it('returns threshold minus cartValue when both are set and positive', () => {
      expect(computeFreeDeliveryGapInr(199, 140)).toBe(59);
      expect(computeFreeDeliveryGapInr(199, 0)).toBe(199);
    });

    it('returns null when threshold or cartValue is missing', () => {
      expect(computeFreeDeliveryGapInr(null, 140)).toBeNull();
      expect(computeFreeDeliveryGapInr(199, null)).toBeNull();
      expect(computeFreeDeliveryGapInr(undefined, undefined)).toBeNull();
    });

    it('returns null when gap is zero or negative', () => {
      expect(computeFreeDeliveryGapInr(199, 199)).toBeNull();
      expect(computeFreeDeliveryGapInr(199, 250)).toBeNull();
    });
  });

  describe('toPublicUserDto', () => {
    it('maps public fields and sets verifiedCircleName to null', () => {
      const id = new Types.ObjectId();
      const author: NearbyAuthor = {
        _id: id,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 1, ordersPooled: 6, feesSavedInr: 180 },
      };

      expect(toPublicUserDto(author)).toEqual({
        id: id.toString(),
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        ratingUp: 5,
        ratingDown: 1,
        verifiedCircleName: null,
      });
    });

    it('falls back to "Deleted user" when name is absent', () => {
      const author: NearbyAuthor = {
        _id: new Types.ObjectId(),
        avatar: { type: 'initial', value: 'blue' },
        stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      };

      expect(toPublicUserDto(author).name).toBe('Deleted user');
    });
  });

  describe('toNearbyPersonDto', () => {
    it('maps VisibleIntent and author without exposing rawDistanceM, location, or coordinates', () => {
      const authorId = new Types.ObjectId();
      const intentId = new Types.ObjectId();
      const createdAt = new Date('2026-12-08T21:00:00.000Z');
      const expiresAt = new Date('2026-12-08T21:30:00.000Z');

      const intent: Intent = {
        _id: intentId,
        userId: authorId,
        groupId: null,
        mode: 'ordering',
        platform: 'blinkit',
        itemName: 'Order at ₹140',
        amountInr: 140,
        cartValueInr: 140,
        freeDeliveryThresholdInr: 199,
        deliveryFeeInr: 30,
        radiusM: 100,
        location: { type: 'Point', coordinates: [77.4465, 28.6331] },
        landmark: 'Block C lobby',
        status: 'active',
        renewCount: 0,
        expiresAt,
        createdAt,
        updatedAt: createdAt,
      };

      const visible: VisibleIntent = {
        intent,
        rawDistanceM: 32.4,
        distanceM: 35,
        samePlatform: true,
      };

      const author: NearbyAuthor = {
        _id: authorId,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 0, ordersPooled: 4, feesSavedInr: 120 },
      };

      const dto = toNearbyPersonDto(visible, author);
      expect(dto).toEqual({
        intentId: intentId.toString(),
        user: {
          id: authorId.toString(),
          name: 'Neha',
          avatar: { type: 'preset', value: 'fox' },
          ratingUp: 5,
          ratingDown: 0,
          verifiedCircleName: null,
        },
        mode: 'ordering',
        platform: 'blinkit',
        samePlatform: true,
        itemName: 'Order at ₹140',
        amountInr: 140,
        cartValueInr: 140,
        freeDeliveryGapInr: 59,
        distanceM: 35,
        landmark: 'Block C lobby',
        circleName: null,
        postedAt: '2026-12-08T21:00:00.000Z',
        expiresAt: '2026-12-08T21:30:00.000Z',
      });
      expect('rawDistanceM' in dto).toBe(false);
      expect('location' in dto).toBe(false);
      expect('coordinates' in dto).toBe(false);
    });

    it('defaults optional cartValueInr and landmark to null', () => {
      const authorId = new Types.ObjectId();
      const now = new Date('2026-12-08T21:00:00.000Z');
      const intent: Intent = {
        _id: new Types.ObjectId(),
        userId: authorId,
        mode: 'need_item',
        platform: 'zepto',
        itemName: 'Bread',
        amountInr: 45,
        radiusM: 50,
        status: 'active',
        renewCount: 0,
        expiresAt: now,
        createdAt: now,
        updatedAt: now,
      };

      const dto = toNearbyPersonDto(
        { intent, rawDistanceM: 12, distanceM: 10, samePlatform: false },
        {
          _id: authorId,
          name: 'Asha',
          avatar: { type: 'initial', value: 'green' },
          stats: { ratingUp: 1, ratingDown: 0, ordersPooled: 1, feesSavedInr: 30 },
        },
      );

      expect(dto.cartValueInr).toBeNull();
      expect(dto.freeDeliveryGapInr).toBeNull();
      expect(dto.landmark).toBeNull();
      expect(dto.circleName).toBeNull();
      expect(dto.samePlatform).toBe(false);
    });
  });
});
