import { Logger } from '@nestjs/common';
import { type Model, Types, mongo } from 'mongoose';

import type { IntentEventsPort } from '../intent-events.port';
import type { Intent } from '../intent.schema';
import type { IntentExpiryNotice } from './intent-expiry-notice.schema';
import { IntentExpirySweeper, SWEEP_INTERVAL_MS } from './intent-expiry.sweeper';

function makeIntent(overrides: Partial<Intent> = {}): Intent {
  const now = new Date('2026-12-14T10:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    groupId: null,
    mode: 'need_item',
    platform: 'blinkit',
    itemName: 'Amul milk',
    amountInr: 34,
    cartValueInr: null,
    freeDeliveryThresholdInr: null,
    deliveryFeeInr: null,
    radiusM: 50,
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: 'Gate 1',
    status: 'active',
    renewCount: 0,
    expiresAt: new Date(now.getTime() + 10 * 60_000),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function makeQueryChain(result: unknown): { lean: jest.Mock; exec: jest.Mock } {
  const exec = jest.fn().mockResolvedValue(result);
  const lean = jest.fn().mockReturnValue({ exec });
  return { lean, exec };
}

describe('IntentExpirySweeper', () => {
  let findMock: jest.Mock;
  let findOneAndUpdateMock: jest.Mock;
  let insertOneMock: jest.Mock;
  let onIntentExpiringMock: jest.Mock;
  let onIntentExpiredMock: jest.Mock;
  let events: IntentEventsPort;
  let sweeper: IntentExpirySweeper;

  beforeEach(() => {
    findMock = jest.fn().mockReturnValue(makeQueryChain([]));
    findOneAndUpdateMock = jest.fn().mockReturnValue(makeQueryChain(null));
    insertOneMock = jest.fn().mockResolvedValue({ acknowledged: true });
    onIntentExpiringMock = jest.fn();
    onIntentExpiredMock = jest.fn();

    const intentsModel = {
      find: findMock,
      findOneAndUpdate: findOneAndUpdateMock,
    } as unknown as Model<Intent>;

    const noticesModel = {
      collection: { insertOne: insertOneMock },
    } as unknown as Model<IntentExpiryNotice>;

    events = {
      onIntentCreated: jest.fn(),
      onIntentUpdated: jest.fn(),
      onIntentRenewed: jest.fn(),
      onIntentStopped: jest.fn(),
      onIntentExpiring: onIntentExpiringMock,
      onIntentExpired: onIntentExpiredMock,
    };

    sweeper = new IntentExpirySweeper(intentsModel, noticesModel, events);
  });

  afterEach(() => {
    sweeper.onModuleDestroy();
    jest.useRealTimers();
    jest.restoreAllMocks();
  });

  it('starts an unrefed interval on init and clears it on destroy', () => {
    jest.useFakeTimers();
    const unrefSpy = jest.fn();
    const fakeTimer = { unref: unrefSpy } as unknown as NodeJS.Timeout;
    const setIntervalSpy = jest.spyOn(global, 'setInterval').mockReturnValue(fakeTimer);
    const clearIntervalSpy = jest.spyOn(global, 'clearInterval').mockImplementation(() => {});
    const tickSpy = jest.spyOn(sweeper, 'tick').mockResolvedValue();

    sweeper.onModuleInit();

    expect(setIntervalSpy).toHaveBeenCalledTimes(1);
    expect(setIntervalSpy).toHaveBeenCalledWith(expect.any(Function), SWEEP_INTERVAL_MS);
    expect(unrefSpy).toHaveBeenCalledTimes(1);

    const callback = setIntervalSpy.mock.calls[0]?.[0] as () => void;
    callback();
    expect(tickSpy).toHaveBeenCalledTimes(1);

    sweeper.onModuleDestroy();
    expect(clearIntervalSpy).toHaveBeenCalledWith(fakeTimer);
  });

  it('skips overlapping ticks while a previous tick is still running', async () => {
    let resolveSweep!: (value: { expired: number; noticed: number }) => void;
    const sweepPromise = new Promise<{ expired: number; noticed: number }>((resolve) => {
      resolveSweep = resolve;
    });
    const sweepSpy = jest.spyOn(sweeper, 'sweepOnce').mockReturnValue(sweepPromise);

    const firstTick = sweeper.tick();
    const secondTick = sweeper.tick();

    expect(sweepSpy).toHaveBeenCalledTimes(1);

    resolveSweep({ expired: 0, noticed: 0 });
    await Promise.all([firstTick, secondTick]);

    // After completion, a subsequent tick runs normally
    await sweeper.tick();
    expect(sweepSpy).toHaveBeenCalledTimes(2);
  });

  it('catches and logs errors in sweepOnce without throwing out of tick', async () => {
    const errorSpy = jest.spyOn(Logger.prototype, 'error').mockImplementation(() => {});
    jest.spyOn(sweeper, 'sweepOnce').mockRejectedValue(new Error('db unavailable'));

    await expect(sweeper.tick()).resolves.toBeUndefined();

    expect(errorSpy).toHaveBeenCalledWith(
      { errorName: 'Error', errorMessage: 'db unavailable' },
      'Intent expiry sweep failed',
    );
  });

  it('expires due intents atomically and passes pre-update snapshot to onIntentExpired', async () => {
    const now = new Date('2026-12-14T10:30:00.000Z');
    const dueIntent = makeIntent({ expiresAt: new Date('2026-12-14T10:29:00.000Z') });
    const alreadyFlippedId = new Types.ObjectId();

    findMock
      .mockReturnValueOnce(makeQueryChain([{ _id: dueIntent._id }, { _id: alreadyFlippedId }]))
      .mockReturnValueOnce(makeQueryChain([]));

    findOneAndUpdateMock
      .mockReturnValueOnce(makeQueryChain(dueIntent))
      .mockReturnValueOnce(makeQueryChain(null));

    const result = await sweeper.sweepOnce(now);

    expect(result).toEqual({ expired: 1, noticed: 0 });
    expect(findOneAndUpdateMock).toHaveBeenNthCalledWith(
      1,
      { _id: dueIntent._id, status: 'active', expiresAt: { $lte: now } },
      { $set: { status: 'expired', expiresAt: now }, $unset: { location: 1 } },
      { returnDocument: 'before' },
    );
    expect(onIntentExpiredMock).toHaveBeenCalledTimes(1);
    expect(onIntentExpiredMock).toHaveBeenCalledWith(dueIntent);
  });

  it('inserts expiry notice once, skips duplicate-key 11000, and rounds minutesLeft', async () => {
    const now = new Date('2026-12-14T10:00:00.000Z');
    const intent61s = makeIntent({ expiresAt: new Date(now.getTime() + 61_000) });
    const intent1ms = makeIntent({ expiresAt: new Date(now.getTime() + 1) });
    const duplicateIntent = makeIntent({ expiresAt: new Date(now.getTime() + 180_000) });

    findMock
      .mockReturnValueOnce(makeQueryChain([]))
      .mockReturnValueOnce(makeQueryChain([intent61s, intent1ms, duplicateIntent]));

    insertOneMock
      .mockResolvedValueOnce({ acknowledged: true })
      .mockResolvedValueOnce({ acknowledged: true })
      .mockRejectedValueOnce({ code: 11000 });

    const result = await sweeper.sweepOnce(now);

    expect(result).toEqual({ expired: 0, noticed: 2 });
    expect(insertOneMock).toHaveBeenCalledTimes(3);
    expect(insertOneMock).toHaveBeenNthCalledWith(1, {
      key: `${intent61s._id.toString()}:${intent61s.expiresAt.toISOString()}`,
      intentId: intent61s._id,
      createdAt: now,
    });
    expect(onIntentExpiringMock).toHaveBeenCalledTimes(2);
    expect(onIntentExpiringMock).toHaveBeenNthCalledWith(1, intent61s, 2);
    expect(onIntentExpiringMock).toHaveBeenNthCalledWith(2, intent1ms, 1);
  });

  it('sends a fresh notice when a renewed intent has a new expiresAt', async () => {
    const now = new Date('2026-12-14T10:00:00.000Z');
    const id = new Types.ObjectId();
    const originalExpires = new Date(now.getTime() + 120_000);
    const renewedExpires = new Date(now.getTime() + 240_000);

    findMock
      .mockReturnValueOnce(makeQueryChain([]))
      .mockReturnValueOnce(makeQueryChain([makeIntent({ _id: id, expiresAt: originalExpires })]))
      .mockReturnValueOnce(makeQueryChain([]))
      .mockReturnValueOnce(makeQueryChain([makeIntent({ _id: id, expiresAt: renewedExpires })]));

    await sweeper.sweepOnce(now);
    await sweeper.sweepOnce(now);

    expect(insertOneMock).toHaveBeenNthCalledWith(
      1,
      expect.objectContaining({ key: `${id.toString()}:${originalExpires.toISOString()}` }),
    );
    expect(insertOneMock).toHaveBeenNthCalledWith(
      2,
      expect.objectContaining({ key: `${id.toString()}:${renewedExpires.toISOString()}` }),
    );
    expect(onIntentExpiringMock).toHaveBeenCalledTimes(2);
  });

  it('rethrows non-duplicate errors from notice insertOne', async () => {
    const now = new Date('2026-12-14T10:00:00.000Z');
    const intent = makeIntent({ expiresAt: new Date(now.getTime() + 120_000) });

    findMock.mockReturnValueOnce(makeQueryChain([])).mockReturnValueOnce(makeQueryChain([intent]));
    insertOneMock.mockRejectedValueOnce(new mongo.MongoServerError({ message: 'write failed' }));

    await expect(sweeper.sweepOnce(now)).rejects.toThrow('write failed');
    expect(onIntentExpiringMock).not.toHaveBeenCalled();
  });
});
