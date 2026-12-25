import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import type { IntentDto } from '../../src/intents/intents.dto';
import { LocationWriteLimiter } from '../../src/intents/location-write-limiter';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../../src/orders/order-history.schema';
import type { RequestAcceptedDto, RequestDto } from '../../src/requests/requests.dto';
import { FAKE_APP_CHECK_TOKEN, type FakeIdentityVerifier } from './fake-identity-verifier';
import { onboard } from './onboard';

const DAY_MS = 24 * 60 * 60_000;
const ORIGIN = { lat: 28.6331, lng: 77.4465 };

export interface Person {
  readonly uid: string;
  readonly token: string;
  readonly userId: string;
  readonly email: string;
}

/** Drives the public API as several people, for tests that need a real request or group. */
export class People {
  private seq = 0;
  private readonly server: App;

  constructor(
    private readonly app: INestApplication,
    private readonly identity: FakeIdentityVerifier,
    private readonly prefix: string,
  ) {
    this.server = app.getHttpServer() as App;
    // People post several intents within seconds here; the limit itself is unit-tested.
    const limiter = app.get<LocationWriteLimiter>(LocationWriteLimiter);
    jest.spyOn(limiter, 'assertAllowed').mockImplementation(() => undefined);
  }

  model<T>(name: string): Model<T> {
    return this.app.get<Model<T>>(getModelToken(name));
  }

  call(
    method: 'get' | 'post' | 'patch' | 'delete',
    path: string,
    who: Pick<Person, 'token'>,
  ): request.Test {
    return request(this.server)
      [method](`/v1${path}`)
      .set('Authorization', `Bearer ${who.token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async create(name: string): Promise<Person> {
    this.seq += 1;
    const uid = `${this.prefix}-${this.seq}`;
    const email = `${uid}@example.com`;
    const token = this.identity.idToken(uid, { email, emailVerified: true });
    const session = await this.call('post', '/auth/session', { token }).expect(201);
    await onboard(this.server, token, name);
    return { uid, token, email, userId: (session.body as { user: { id: string } }).user.id };
  }

  async postIntent(who: Person): Promise<IntentDto> {
    const res = await this.call('post', '/intents', who)
      .send({
        platform: 'blinkit',
        cartValueInr: 40,
        freeDeliveryGapInr: 159,
        radiusM: 200,
        location: ORIGIN,
      })
      .expect(201);
    return res.body as IntentDto;
  }

  async sendRequest(from: Person, to: Person): Promise<RequestDto> {
    await this.postIntent(from);
    const target = await this.postIntent(to);
    const res = await this.call('post', '/requests', from)
      .send({ toIntentId: target.id })
      .expect(201);
    return res.body as RequestDto;
  }

  /** An old finished order together, so a report from `a` about `b` counts for auto-hide. */
  async orderedTogether(a: Person, b: Person, daysAgo: number): Promise<void> {
    const row: Omit<OrderHistory, '_id' | 'userId'> = {
      groupRef: new Types.ObjectId().toHexString(),
      closedAt: new Date(Date.now() - daysAgo * DAY_MS),
      platform: 'blinkit',
      origin: 'match',
      groupSize: 2,
      role: 'joiner',
      cartValueInr: 40,
      shareInr: 40,
      feeSavedInr: 25,
      coMembers: [],
    };
    await this.model<OrderHistory>(ORDER_HISTORY_MODEL).create([
      { ...row, userId: new Types.ObjectId(a.userId) },
      { ...row, userId: new Types.ObjectId(b.userId) },
    ]);
  }

  /** Two people in a fresh `host_needed` group; returns its id. */
  async formGroup(from: Person, to: Person): Promise<string> {
    const sent = await this.sendRequest(from, to);
    const res = await this.call('post', `/requests/${sent.id}/accept`, to).expect(200);
    return (res.body as RequestAcceptedDto).group.id;
  }
}
