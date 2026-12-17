import { Types } from 'mongoose';

import type { Intent } from '../intents/intent.schema';
import {
  firstNameOf,
  toNearbyGroupDto,
  toNearbyPersonDto,
  toPublicUserDto,
  type NearbyAuthor,
} from './nearby.mapper';
import type { VisibleIntent } from './visibility/nearby-visibility.service';

describe('nearby.mapper', () => {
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
        platform: 'blinkit',
        cartValueInr: 140,
        freeDeliveryGapInr: 59,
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
      };

      const author: NearbyAuthor = {
        _id: authorId,
        name: 'Neha',
        avatar: { type: 'preset', value: 'fox' },
        stats: { ratingUp: 5, ratingDown: 0, ordersPooled: 4, feesSavedInr: 120 },
      };

      const dto = toNearbyPersonDto(visible, author, 100);
      expect(dto).toEqual({
        kind: 'person',
        intentId: intentId.toString(),
        user: {
          id: authorId.toString(),
          name: 'Neha',
          avatar: { type: 'preset', value: 'fox' },
          ratingUp: 5,
          ratingDown: 0,
          verifiedCircleName: null,
        },
        platform: 'blinkit',
        cartValueInr: 140,
        freeDeliveryGapInr: 59,
        closesMyGap: true,
        distanceM: 35,
        landmark: 'Block C lobby',
        circleName: null,
        groupId: null,
        memberCount: null,
        memberFirstNames: [],
        hasHost: false,
        postedAt: '2026-12-08T21:00:00.000Z',
        expiresAt: '2026-12-08T21:30:00.000Z',
      });
      expect('rawDistanceM' in dto).toBe(false);
      expect('location' in dto).toBe(false);
      expect('coordinates' in dto).toBe(false);
    });

    it('sets closesMyGap false when the cart is below my gap, and landmark null', () => {
      const authorId = new Types.ObjectId();
      const now = new Date('2026-12-08T21:00:00.000Z');
      const intent: Intent = {
        _id: new Types.ObjectId(),
        userId: authorId,
        platform: 'zepto',
        cartValueInr: 45,
        freeDeliveryGapInr: 50,
        radiusM: 50,
        status: 'active',
        renewCount: 0,
        expiresAt: now,
        createdAt: now,
        updatedAt: now,
      };

      const dto = toNearbyPersonDto(
        { intent, distanceM: 10 },
        {
          _id: authorId,
          name: 'Asha',
          avatar: { type: 'initial', value: 'green' },
          stats: { ratingUp: 1, ratingDown: 0, ordersPooled: 1, feesSavedInr: 30 },
        },
        46,
      );

      expect(dto.closesMyGap).toBe(false);
      expect(dto.landmark).toBeNull();
      expect(dto.circleName).toBeNull();
    });

    it('treats an exact match of my gap as closing it', () => {
      const now = new Date('2026-12-08T21:00:00.000Z');
      const intent = {
        _id: new Types.ObjectId(),
        platform: 'zepto' as const,
        cartValueInr: 45,
        freeDeliveryGapInr: 0,
        landmark: null,
        expiresAt: now,
        createdAt: now,
      } as Intent;
      const author = {
        _id: new Types.ObjectId(),
        avatar: { type: 'initial' as const, value: 'green' },
        stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      };
      expect(toNearbyPersonDto({ intent, distanceM: 10 }, author, 45).closesMyGap).toBe(true);
    });
  });

  describe('toNearbyGroupDto', () => {
    it('maps a group blip with person fields null and caps first names at 3', () => {
      const anchorId = new Types.ObjectId();
      const now = new Date('2026-12-08T21:00:00.000Z');
      const dto = toNearbyGroupDto(
        {
          groupId: 'g1',
          memberCount: 3,
          memberFirstNames: ['Riya', 'Kunal', 'Aman', 'Extra'],
          combinedCartInr: 150,
          remainingGapInr: 49,
          hasHost: false,
        },
        { _id: anchorId, platform: 'blinkit', createdAt: now, expiresAt: now },
        20,
        119,
      );
      expect(dto).toEqual({
        kind: 'group',
        intentId: anchorId.toString(),
        platform: 'blinkit',
        cartValueInr: 150,
        freeDeliveryGapInr: 49,
        closesMyGap: true,
        distanceM: 20,
        user: null,
        landmark: null,
        circleName: null,
        groupId: 'g1',
        memberCount: 3,
        memberFirstNames: ['Riya', 'Kunal', 'Aman'],
        hasHost: false,
        postedAt: now.toISOString(),
        expiresAt: now.toISOString(),
      });
    });

    it('firstNameOf takes the first word and falls back to Someone', () => {
      expect(firstNameOf('  Riya  Sharma ')).toBe('Riya');
      expect(firstNameOf(undefined)).toBe('Someone');
      expect(firstNameOf('   ')).toBe('Someone');
    });
  });
});
