import { Types } from 'mongoose';

import { toIntentDto } from './intent.mapper';
import type { Intent } from './intent.schema';

describe('toIntentDto', () => {
  it('maps stored Intent to IntentDto and never exposes location or coordinates', () => {
    const id = new Types.ObjectId();
    const userId = new Types.ObjectId();
    const createdAt = new Date('2026-12-08T21:00:00.000Z');
    const expiresAt = new Date('2026-12-08T21:30:00.000Z');

    const intent: Intent = {
      _id: id,
      userId,
      groupId: null,
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Amul milk 500 ml',
      amountInr: 34,
      cartValueInr: null,
      freeDeliveryThresholdInr: null,
      deliveryFeeInr: null,
      radiusM: 50,
      location: { type: 'Point', coordinates: [77.4465, 28.6331] },
      landmark: 'Block C lobby',
      status: 'active',
      renewCount: 0,
      expiresAt,
      createdAt,
      updatedAt: createdAt,
    };

    const dto = toIntentDto(intent);
    expect(dto).toEqual({
      id: id.toString(),
      groupId: null,
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Amul milk 500 ml',
      amountInr: 34,
      cartValueInr: null,
      freeDeliveryThresholdInr: null,
      deliveryFeeInr: null,
      radiusM: 50,
      landmark: 'Block C lobby',
      status: 'active',
      renewCount: 0,
      expiresAt: '2026-12-08T21:30:00.000Z',
      createdAt: '2026-12-08T21:00:00.000Z',
    });
    expect('location' in dto).toBe(false);
    expect('coordinates' in dto).toBe(false);
  });

  it('converts groupId to string when present and defaults optional fields to null', () => {
    const id = new Types.ObjectId();
    const groupId = new Types.ObjectId();
    const now = new Date('2026-12-08T21:00:00.000Z');

    const intent: Intent = {
      _id: id,
      userId: new Types.ObjectId(),
      groupId,
      mode: 'ordering',
      platform: 'zepto',
      itemName: 'Bread',
      amountInr: 45,
      radiusM: 200,
      status: 'active',
      renewCount: 2,
      expiresAt: now,
      createdAt: now,
      updatedAt: now,
    };

    const dto = toIntentDto(intent);
    expect(dto.groupId).toBe(groupId.toString());
    expect(dto.cartValueInr).toBeNull();
    expect(dto.freeDeliveryThresholdInr).toBeNull();
    expect(dto.deliveryFeeInr).toBeNull();
    expect(dto.landmark).toBeNull();
  });
});
