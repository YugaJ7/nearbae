import { type INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Types, type Model } from 'mongoose';

import {
  INTENT_EXPIRY_NOTICE_MODEL,
  type IntentExpiryNotice,
} from '../src/intents/expiry/intent-expiry-notice.schema';
import { IntentExpiryModule } from '../src/intents/expiry/intent-expiry.module';
import { IntentExpirySweeper } from '../src/intents/expiry/intent-expiry.sweeper';
import { INTENT_EVENTS, type IntentEventsPort } from '../src/intents/intent-events.port';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import { createTestApp } from './support/test-app';

describe('IntentExpirySweeper (e2e)', () => {
  let app: INestApplication;
  let sweeper: IntentExpirySweeper;
  let intents: Model<Intent>;
  let notices: Model<IntentExpiryNotice>;
  let events: IntentEventsPort;

  beforeAll(async () => {
    app = await createTestApp();
    sweeper = app.get(IntentExpirySweeper);
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    notices = app.get<Model<IntentExpiryNotice>>(getModelToken(INTENT_EXPIRY_NOTICE_MODEL));
    events = app.select(IntentExpiryModule).get<IntentEventsPort>(INTENT_EVENTS);
    await intents.syncIndexes();
    await notices.syncIndexes();
  });

  afterAll(async () => {
    await app.close();
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('sends one expiry notice 5 min before expiry and expires due intents with pre-update location snapshot', async () => {
    const now = new Date('2026-12-14T12:00:00.000Z');
    const threeMinutesLater = new Date(now.getTime() + 3 * 60_000);
    const created = await intents.create({
      userId: new Types.ObjectId(),
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Amul butter',
      amountInr: 56,
      radiusM: 50,
      location: { type: 'Point', coordinates: [77.4465, 28.6331] },
      status: 'active',
      renewCount: 0,
      expiresAt: threeMinutesLater,
    });

    const expiringSpy = jest.spyOn(events, 'onIntentExpiring');
    const expiredSpy = jest.spyOn(events, 'onIntentExpired');

    // First sweep: within 5-minute window -> 1 notice sent
    const first = await sweeper.sweepOnce(now);
    expect(first).toEqual({ expired: 0, noticed: 1 });
    expect(expiringSpy).toHaveBeenCalledTimes(1);
    expect(expiringSpy).toHaveBeenCalledWith(expect.objectContaining({ _id: created._id }), 3);
    expect(expiredSpy).not.toHaveBeenCalled();

    // Second sweep at the same time -> idempotent, no second notice
    const second = await sweeper.sweepOnce(now);
    expect(second).toEqual({ expired: 0, noticed: 0 });
    expect(expiringSpy).toHaveBeenCalledTimes(1);

    // Move expiresAt into the past -> sweep expires it and emits pre-update snapshot with location
    await intents.updateOne(
      { _id: created._id },
      { $set: { expiresAt: new Date(now.getTime() - 10_000) } },
    );

    const third = await sweeper.sweepOnce(now);
    expect(third).toEqual({ expired: 1, noticed: 0 });
    expect(expiredSpy).toHaveBeenCalledTimes(1);
    const snapshot = expiredSpy.mock.calls[0]?.[0];
    expect(snapshot?._id).toEqual(created._id);
    expect(snapshot?.location).toEqual({
      type: 'Point',
      coordinates: [77.4465, 28.6331],
    });

    const storedAfterExpiry = await intents.findById(created._id).lean<Intent>().exec();
    expect(storedAfterExpiry?.status).toBe('expired');
    expect(storedAfterExpiry?.expiresAt).toEqual(now);
    expect(storedAfterExpiry?.location).toBeUndefined();

    // Fourth sweep at the same time -> idempotent, onIntentExpired not called again
    const fourth = await sweeper.sweepOnce(now);
    expect(fourth).toEqual({ expired: 0, noticed: 0 });
    expect(expiredSpy).toHaveBeenCalledTimes(1);
  });
});
