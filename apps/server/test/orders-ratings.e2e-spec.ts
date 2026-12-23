import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../src/orders/order-history.schema';
import type { OrderHistoryPageDto } from '../src/orders/orders.mapper';
import { RATING_PROMPT_MODEL, type RatingPrompt } from '../src/ratings/rating-prompt.schema';
import { RATING_MODEL, type Rating } from '../src/ratings/rating.schema';
import type { RatingPromptListDto } from '../src/ratings/ratings.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

describe('/v1/me/orders & /v1/me/rating-prompts (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let orderHistory: Model<OrderHistory>;
  let ratingPrompts: Model<RatingPrompt>;
  let ratings: Model<Rating>;
  let userSeq = 0;

  beforeAll(async () => {
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const { AppModule } = require('../src/app.module') as { AppModule: Type };

    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .compile();

    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    orderHistory = app.get<Model<OrderHistory>>(getModelToken(ORDER_HISTORY_MODEL));
    ratingPrompts = app.get<Model<RatingPrompt>>(getModelToken(RATING_PROMPT_MODEL));
    ratings = app.get<Model<Rating>>(getModelToken(RATING_MODEL));

    await Promise.all([
      users.syncIndexes(),
      orderHistory.syncIndexes(),
      ratingPrompts.syncIndexes(),
      ratings.syncIndexes(),
    ]);
  });

  beforeEach(async () => {
    await Promise.all([
      ratings.deleteMany({}),
      ratingPrompts.deleteMany({}),
      orderHistory.deleteMany({}),
      users.deleteMany({}),
    ]);
  });

  afterAll(async () => {
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createOnboardedUser(name: string): Promise<{ token: string; user: User }> {
    userSeq += 1;
    const uid = `ord-rat-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    if (doc === null) throw new Error(`User not found for ${uid}`);
    return { token, user: doc };
  }

  it('GET /v1/me/orders returns caller history newest first with cursor pagination and totals', async () => {
    const alice = await createOnboardedUser('Alice');
    const bob = await createOnboardedUser('Bob');

    await users
      .updateOne(
        { _id: alice.user._id },
        { $set: { 'stats.ordersPooled': 2, 'stats.feesSavedInr': 55 } },
      )
      .exec();

    const olderDate = new Date('2026-12-06T12:00:00.000Z');
    const newerDate = new Date('2026-12-07T18:40:00.000Z');

    await orderHistory.insertMany([
      {
        userId: alice.user._id,
        groupRef: new Types.ObjectId().toHexString(),
        closedAt: olderDate,
        platform: 'zepto',
        origin: 'run',
        groupSize: 2,
        role: 'host',
        cartValueInr: 120,
        shareInr: 120,
        feeSavedInr: 25,
        coMembers: ['Bob'],
      },
      {
        userId: alice.user._id,
        groupRef: new Types.ObjectId().toHexString(),
        closedAt: newerDate,
        platform: 'blinkit',
        origin: 'match',
        groupSize: 3,
        role: 'joiner',
        cartValueInr: 80,
        shareInr: 34,
        feeSavedInr: 30,
        coMembers: ['Neha', 'Kunal'],
      },
      {
        userId: bob.user._id,
        groupRef: new Types.ObjectId().toHexString(),
        closedAt: newerDate,
        platform: 'blinkit',
        origin: 'match',
        groupSize: 2,
        role: 'host',
        cartValueInr: 90,
        shareInr: 90,
        feeSavedInr: 20,
        coMembers: ['Alice'],
      },
    ]);

    const page1Res = await auth(request(server).get('/v1/me/orders?limit=1'), alice.token).expect(
      200,
    );
    const page1 = page1Res.body as OrderHistoryPageDto;
    expect(page1.items).toHaveLength(1);
    expect(page1.items[0]?.platform).toBe('blinkit');
    expect(page1.items[0]?.coMembers).toEqual(['Neha', 'Kunal']);
    expect(page1.nextBefore).not.toBeNull();
    expect(page1.totals).toEqual({ ordersPooled: 2, feesSavedInr: 55 });

    const page2Res = await auth(
      request(server).get(`/v1/me/orders?limit=1&before=${page1.nextBefore}`),
      alice.token,
    ).expect(200);
    const page2 = page2Res.body as OrderHistoryPageDto;
    expect(page2.items).toHaveLength(1);
    expect(page2.items[0]?.platform).toBe('zepto');
    expect(page2.nextBefore).toBeNull();
  });

  it('lists open prompts, submits ratings (updating stats), and handles error cases', async () => {
    const rater = await createOnboardedUser('Rater');
    const targetUp = await createOnboardedUser('TargetUp');
    const targetDown = await createOnboardedUser('TargetDown');
    const outsider = await createOnboardedUser('Outsider');

    const now = Date.now();
    const openPrompt = await ratingPrompts.create({
      userId: rater.user._id,
      orderRef: new Types.ObjectId().toHexString(),
      platform: 'blinkit',
      closedAt: new Date(now - 60_000),
      expiresAt: new Date(now + 24 * 60 * 60_000),
      targets: [
        { userId: targetUp.user._id, firstName: 'TargetUp', avatar: targetUp.user.avatar },
        { userId: targetDown.user._id, firstName: 'TargetDown', avatar: targetDown.user.avatar },
      ],
    });

    const expiredPrompt = await ratingPrompts.create({
      userId: rater.user._id,
      orderRef: new Types.ObjectId().toHexString(),
      platform: 'zepto',
      closedAt: new Date(now - 25 * 60 * 60_000),
      expiresAt: new Date(now - 60_000),
      targets: [{ userId: targetUp.user._id, firstName: 'TargetUp', avatar: targetUp.user.avatar }],
    });

    const otherUserPrompt = await ratingPrompts.create({
      userId: outsider.user._id,
      orderRef: new Types.ObjectId().toHexString(),
      platform: 'blinkit',
      closedAt: new Date(now - 60_000),
      expiresAt: new Date(now + 24 * 60 * 60_000),
      targets: [{ userId: rater.user._id, firstName: 'Rater', avatar: rater.user.avatar }],
    });

    const listRes = await auth(request(server).get('/v1/me/rating-prompts'), rater.token).expect(
      200,
    );
    const listBody = listRes.body as RatingPromptListDto;
    expect(listBody.items).toHaveLength(1);
    expect(listBody.items[0]?.id).toBe(openPrompt._id.toHexString());

    // Someone else's prompt -> 404
    await auth(
      request(server).post(`/v1/me/rating-prompts/${otherUserPrompt._id.toHexString()}`),
      rater.token,
    )
      .send({ ratings: [{ toUserId: rater.user._id.toHexString(), positive: true }] })
      .expect(404);

    // Expired prompt -> 404
    await auth(
      request(server).post(`/v1/me/rating-prompts/${expiredPrompt._id.toHexString()}`),
      rater.token,
    )
      .send({ ratings: [{ toUserId: targetUp.user._id.toHexString(), positive: true }] })
      .expect(404);

    // Non-target user -> 403 RATING_NOT_ALLOWED
    const notAllowedRes = await auth(
      request(server).post(`/v1/me/rating-prompts/${openPrompt._id.toHexString()}`),
      rater.token,
    )
      .send({ ratings: [{ toUserId: outsider.user._id.toHexString(), positive: true }] })
      .expect(403);
    expect((notAllowedRes.body as { error: { code: string } }).error.code).toBe(
      'RATING_NOT_ALLOWED',
    );

    // Tags on negative rating -> 400 VALIDATION_FAILED
    const badTagsRes = await auth(
      request(server).post(`/v1/me/rating-prompts/${openPrompt._id.toHexString()}`),
      rater.token,
    )
      .send({
        ratings: [
          {
            toUserId: targetDown.user._id.toHexString(),
            positive: false,
            tags: ['paid_on_time'],
          },
        ],
      })
      .expect(400);
    expect((badTagsRes.body as { error: { code: string } }).error.code).toBe('VALIDATION_FAILED');

    // Valid submit -> 204, stats increment, prompt deleted
    await auth(
      request(server).post(`/v1/me/rating-prompts/${openPrompt._id.toHexString()}`),
      rater.token,
    )
      .send({
        ratings: [
          {
            toUserId: targetUp.user._id.toHexString(),
            positive: true,
            tags: ['paid_on_time', 'friendly'],
          },
          {
            toUserId: targetDown.user._id.toHexString(),
            positive: false,
          },
        ],
      })
      .expect(204);

    const [updatedUp, updatedDown, remainingPrompt, storedRatings] = await Promise.all([
      users.findById(targetUp.user._id).lean<User>().exec(),
      users.findById(targetDown.user._id).lean<User>().exec(),
      ratingPrompts.findById(openPrompt._id).lean<RatingPrompt>().exec(),
      ratings.find({ orderRef: openPrompt.orderRef }).lean<Rating[]>().exec(),
    ]);

    expect(updatedUp?.stats.ratingUp).toBe(1);
    expect(updatedUp?.stats.ratingDown).toBe(0);
    expect(updatedDown?.stats.ratingUp).toBe(0);
    expect(updatedDown?.stats.ratingDown).toBe(1);
    expect(remainingPrompt).toBeNull();
    expect(storedRatings).toHaveLength(2);
  });

  it('DELETE /v1/me/rating-prompts/:promptId skips own prompt and returns 204 even if missing', async () => {
    const user = await createOnboardedUser('Skipper');
    const target = await createOnboardedUser('Target');
    const now = Date.now();

    const prompt = await ratingPrompts.create({
      userId: user.user._id,
      orderRef: new Types.ObjectId().toHexString(),
      platform: 'blinkit',
      closedAt: new Date(now - 60_000),
      expiresAt: new Date(now + 24 * 60 * 60_000),
      targets: [{ userId: target.user._id, firstName: 'Target', avatar: target.user.avatar }],
    });

    await auth(
      request(server).delete(`/v1/me/rating-prompts/${prompt._id.toHexString()}`),
      user.token,
    ).expect(204);

    expect(await ratingPrompts.findById(prompt._id).lean().exec()).toBeNull();

    // Missing prompt -> still 204
    await auth(
      request(server).delete(`/v1/me/rating-prompts/${prompt._id.toHexString()}`),
      user.token,
    ).expect(204);
  });
});
