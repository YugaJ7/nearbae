import { HttpStatus, Logger } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { RequestAcceptService } from '../requests/request-accept.service';
import type { Request } from '../requests/request.schema';
import type { RequestsService } from '../requests/requests.service';
import type { User } from '../users/user.schema';
import { SEED_AUTO_RESPOND_POLL_MS, SeedAutoResponder } from './seed-auto-responder';

function makeRequest(overrides: Partial<Request> = {}): Request {
  const now = new Date('2026-12-16T12:00:00.000Z');
  return {
    _id: new Types.ObjectId(),
    fromUserId: new Types.ObjectId(),
    toUserId: new Types.ObjectId(),
    fromIntentId: new Types.ObjectId(),
    toIntentId: new Types.ObjectId(),
    fromMode: 'need_item',
    toMode: 'ordering',
    platform: 'blinkit',
    amountInr: 50,
    distanceM: 25,
    groupId: null,
    status: 'pending',
    cancelReason: null,
    expiresAt: new Date(now.getTime() + 60_000),
    respondedAt: null,
    purgeAt: new Date(now.getTime() + 86_400_000),
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function makeUser(id: Types.ObjectId): User {
  return {
    _id: id,
    firebaseUid: `seed-${id.toHexString()}`,
    email: `${id.toHexString()}@seed.nearbae.invalid`,
    emailDomain: 'seed.nearbae.invalid',
    emailVerified: true,
    name: 'Aarav',
    avatar: { type: 'initial', value: '#123456' },
    stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
    legal: {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      acceptedAt: new Date(),
      ageConfirmedAt: new Date(),
    },
    status: 'active',
    isSeed: true,
  } as unknown as User;
}

describe('SeedAutoResponder', () => {
  function makeDeps(rng: () => number = () => 0.25) {
    let pendingRequests: Request[] = [];
    const userMap = new Map<string, User>();

    const requestsModel = {
      find: jest.fn((filter: { toUserId: { $in: Types.ObjectId[] }; status: string }) => {
        const allowed = new Set(filter.toUserId.$in.map((id) => id.toHexString()));
        const matched = pendingRequests.filter(
          (r) => r.status === filter.status && allowed.has(r.toUserId.toHexString()),
        );
        return {
          lean: () => ({
            exec: () => Promise.resolve(matched),
          }),
        };
      }),
    };

    const usersModel = {
      findById: jest.fn((id: Types.ObjectId) => ({
        lean: () => ({
          exec: () => Promise.resolve(userMap.get(id.toHexString()) ?? null),
        }),
      })),
    };

    const acceptService = {
      accept: jest.fn().mockResolvedValue({}),
    } as unknown as jest.Mocked<Pick<RequestAcceptService, 'accept'>>;

    const requestsService = {
      decline: jest.fn().mockResolvedValue({}),
    } as unknown as jest.Mocked<Pick<RequestsService, 'decline'>>;

    const responder = new SeedAutoResponder(
      requestsModel as never,
      usersModel as never,
      requestsService as unknown as RequestsService,
      acceptService as unknown as RequestAcceptService,
      rng,
    );

    return {
      responder,
      requestsModel,
      usersModel,
      acceptService,
      requestsService,
      setPending: (reqs: Request[]) => {
        pendingRequests = reqs;
      },
      addUser: (user: User) => {
        userMap.set(user._id.toHexString(), user);
      },
    };
  }

  afterEach(() => {
    jest.restoreAllMocks();
    jest.useRealTimers();
  });

  it('does nothing when cfg is undefined or enabled is false', async () => {
    const { responder, requestsModel } = makeDeps();
    const seedId = new Types.ObjectId().toHexString();

    responder.configure([seedId], undefined);
    await responder.tick();
    expect(requestsModel.find).not.toHaveBeenCalled();

    responder.configure([seedId], { enabled: false, minDelayS: 0, maxDelayS: 1, acceptRatio: 1 });
    await responder.tick();
    expect(requestsModel.find).not.toHaveBeenCalled();
  });

  it('waits until dueAt and accepts when rng < acceptRatio', async () => {
    // rng = 0.25 -> delay in [10, 10] = 10s, accept = 0.25 < 0.5 -> true
    const { responder, acceptService, requestsService, setPending, addUser } = makeDeps(() => 0.25);
    const seedId = new Types.ObjectId();
    const user = makeUser(seedId);
    addUser(user);

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req = makeRequest({ toUserId: seedId, createdAt });
    setPending([req]);

    responder.configure([seedId.toHexString()], {
      enabled: true,
      minDelayS: 10,
      maxDelayS: 10,
      acceptRatio: 0.5,
    });

    // Not due yet (9.999 s after createdAt)
    await responder.tick(new Date(createdAt.getTime() + 9_999));
    expect(acceptService.accept).not.toHaveBeenCalled();
    expect(requestsService.decline).not.toHaveBeenCalled();

    // Due (10.000 s after createdAt)
    const dueNow = new Date(createdAt.getTime() + 10_000);
    await responder.tick(dueNow);
    expect(acceptService.accept).toHaveBeenCalledTimes(1);
    expect(acceptService.accept).toHaveBeenCalledWith(user, req._id, dueNow);
    expect(requestsService.decline).not.toHaveBeenCalled();
  });

  it('declines when due and rng >= acceptRatio', async () => {
    // rng = 0.8 -> accept = 0.8 < 0.5 -> false
    const { responder, acceptService, requestsService, setPending, addUser } = makeDeps(() => 0.8);
    const seedId = new Types.ObjectId();
    const user = makeUser(seedId);
    addUser(user);

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req = makeRequest({ toUserId: seedId, createdAt });
    setPending([req]);

    responder.configure([seedId.toHexString()], {
      minDelayS: 2,
      maxDelayS: 2,
      acceptRatio: 0.5,
    });

    const dueNow = new Date(createdAt.getTime() + 2_000);
    await responder.tick(dueNow);
    expect(requestsService.decline).toHaveBeenCalledTimes(1);
    expect(requestsService.decline).toHaveBeenCalledWith(user, req._id, dueNow);
    expect(acceptService.accept).not.toHaveBeenCalled();
  });

  it('uses maxDelayS for both min and max when minDelayS > maxDelayS', async () => {
    // rng = 0.99 would give max if range > 0, or 5s if clamped to max=5
    const { responder, acceptService, setPending, addUser } = makeDeps(() => 0.1);
    const seedId = new Types.ObjectId();
    addUser(makeUser(seedId));

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req = makeRequest({ toUserId: seedId, createdAt });
    setPending([req]);

    responder.configure([seedId.toHexString()], {
      minDelayS: 20,
      maxDelayS: 5,
      acceptRatio: 1,
    });

    await responder.tick(new Date(createdAt.getTime() + 4_999));
    expect(acceptService.accept).not.toHaveBeenCalled();

    await responder.tick(new Date(createdAt.getTime() + 5_000));
    expect(acceptService.accept).toHaveBeenCalledTimes(1);
  });

  it('logs warn with requestId and code on accept error, removes plan, and still handles next request', async () => {
    const warnSpy = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const { responder, acceptService, setPending, addUser } = makeDeps(() => 0.1);

    const seedId = new Types.ObjectId();
    addUser(makeUser(seedId));

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req1 = makeRequest({ toUserId: seedId, createdAt });
    const req2 = makeRequest({ toUserId: seedId, createdAt });
    setPending([req1, req2]);

    acceptService.accept
      .mockRejectedValueOnce(new AppException('REQUEST_EXPIRED', 'expired', HttpStatus.CONFLICT))
      .mockResolvedValueOnce({} as never);

    responder.configure([seedId.toHexString()], { minDelayS: 0, maxDelayS: 1, acceptRatio: 1 });

    await responder.tick(new Date(createdAt.getTime() + 1_000));
    expect(acceptService.accept).toHaveBeenCalledTimes(2);
    expect(warnSpy).toHaveBeenCalledWith(
      { requestId: req1._id.toHexString(), code: 'REQUEST_EXPIRED' },
      'seed auto-respond failed',
    );
  });

  it('removes plan on error and does not retry even if request stays pending', async () => {
    const warnSpy = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const { responder, acceptService, setPending, addUser } = makeDeps(() => 0.1);

    const seedId = new Types.ObjectId();
    addUser(makeUser(seedId));

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req1 = makeRequest({ toUserId: seedId, createdAt });
    setPending([req1]);

    acceptService.accept.mockRejectedValueOnce(new Error('unexpected'));
    responder.configure([seedId.toHexString()], { minDelayS: 0, maxDelayS: 1, acceptRatio: 1 });

    await responder.tick(new Date(createdAt.getTime() + 1_000));
    expect(warnSpy).toHaveBeenCalledWith(
      { requestId: req1._id.toHexString(), code: 'UNKNOWN' },
      'seed auto-respond failed',
    );

    // Now remove req1 and add req2 to verify normal operation continues, and req1 isn't stuck
    const req2 = makeRequest({ toUserId: seedId, createdAt });
    setPending([req2]);
    acceptService.accept.mockResolvedValueOnce({} as never);
    await responder.tick(new Date(createdAt.getTime() + 2_000));
    expect(acceptService.accept).toHaveBeenCalledTimes(2);
  });

  it('ignores requests to non-seed users', async () => {
    const { responder, acceptService, requestsService, setPending, addUser } = makeDeps(() => 0.1);
    const seedId = new Types.ObjectId();
    const nonSeedId = new Types.ObjectId();
    addUser(makeUser(seedId));
    addUser(makeUser(nonSeedId));

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const nonSeedReq = makeRequest({ toUserId: nonSeedId, createdAt });
    setPending([nonSeedReq]);

    responder.configure([seedId.toHexString()], { minDelayS: 0, maxDelayS: 1, acceptRatio: 1 });
    await responder.tick(new Date(createdAt.getTime() + 5_000));

    expect(acceptService.accept).not.toHaveBeenCalled();
    expect(requestsService.decline).not.toHaveBeenCalled();
  });

  it('reset clears configured seed users and pending plans', async () => {
    const { responder, requestsModel, acceptService, setPending, addUser } = makeDeps(() => 0.1);
    const seedId = new Types.ObjectId();
    addUser(makeUser(seedId));

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req = makeRequest({ toUserId: seedId, createdAt });
    setPending([req]);

    responder.configure([seedId.toHexString()], { minDelayS: 10, maxDelayS: 10, acceptRatio: 1 });
    // Plan created, not due yet
    await responder.tick(createdAt);
    expect(requestsModel.find).toHaveBeenCalledTimes(1);

    responder.reset();
    await responder.tick(new Date(createdAt.getTime() + 20_000));
    // No query executed after reset
    expect(requestsModel.find).toHaveBeenCalledTimes(1);
    expect(acceptService.accept).not.toHaveBeenCalled();
  });

  it('drops plans when a request is no longer pending', async () => {
    const { responder, acceptService, setPending, addUser } = makeDeps(() => 0.1);
    const seedId = new Types.ObjectId();
    addUser(makeUser(seedId));

    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req = makeRequest({ toUserId: seedId, createdAt });
    setPending([req]);

    responder.configure([seedId.toHexString()], { minDelayS: 10, maxDelayS: 10, acceptRatio: 1 });
    await responder.tick(createdAt); // planned for +10s

    // Request was cancelled/expired before dueAt
    setPending([]);
    await responder.tick(new Date(createdAt.getTime() + 5_000));
    expect(acceptService.accept).not.toHaveBeenCalled();
  });

  it('guards against overlapping ticks', async () => {
    const { responder, requestsModel, setPending, addUser } = makeDeps(() => 0.1);
    const seedId = new Types.ObjectId();
    addUser(makeUser(seedId));
    const req = makeRequest({ toUserId: seedId });
    setPending([req]);

    let resolveExec!: (value: Request[]) => void;
    requestsModel.find.mockReturnValueOnce({
      lean: () => ({
        exec: () =>
          new Promise<Request[]>((resolve) => {
            resolveExec = resolve;
          }),
      }),
    });

    responder.configure([seedId.toHexString()], { minDelayS: 10, maxDelayS: 10, acceptRatio: 1 });

    const first = responder.tick();
    const second = responder.tick(); // should return immediately without calling find() again
    expect(requestsModel.find).toHaveBeenCalledTimes(1);

    resolveExec([]);
    await Promise.all([first, second]);
  });

  it('logs warn and skips when seed user is missing from db', async () => {
    const warnSpy = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
    const { responder, acceptService, setPending } = makeDeps(() => 0.1);
    const seedId = new Types.ObjectId();
    const createdAt = new Date('2026-12-16T12:00:00.000Z');
    const req = makeRequest({ toUserId: seedId, createdAt });
    setPending([req]);

    responder.configure([seedId.toHexString()], { minDelayS: 0, maxDelayS: 1, acceptRatio: 1 });
    await responder.tick(new Date(createdAt.getTime() + 1_000));

    expect(acceptService.accept).not.toHaveBeenCalled();
    expect(warnSpy).toHaveBeenCalledWith(
      { requestId: req._id.toHexString(), code: 'USER_NOT_FOUND' },
      'seed auto-respond skipped',
    );
  });

  it('starts an unrefed interval onModuleInit and clears it onModuleDestroy', () => {
    jest.useFakeTimers();
    const { responder } = makeDeps();
    const tickSpy = jest.spyOn(responder, 'tick').mockResolvedValue();

    responder.onModuleInit();
    jest.advanceTimersByTime(SEED_AUTO_RESPOND_POLL_MS);
    expect(tickSpy).toHaveBeenCalledTimes(1);

    responder.onModuleDestroy();
    jest.advanceTimersByTime(SEED_AUTO_RESPOND_POLL_MS * 3);
    expect(tickSpy).toHaveBeenCalledTimes(1);
  });
});
