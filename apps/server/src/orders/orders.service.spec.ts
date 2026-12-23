import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { User } from '../users/user.schema';
import type { OrderHistory } from './order-history.schema';
import { OrdersService } from './orders.service';

function makeOrderModel(docs: OrderHistory[]) {
  const exec = jest.fn().mockResolvedValue(docs);
  const lean = jest.fn().mockReturnValue({ exec });
  const limit = jest.fn().mockReturnValue({ lean });
  const sort = jest.fn().mockReturnValue({ limit });
  const find = jest.fn().mockReturnValue({ sort });
  return { find, sort, limit, exec };
}

describe('OrdersService', () => {
  const userId = new Types.ObjectId();
  const user = {
    _id: userId,
    stats: { ratingUp: 2, ratingDown: 0, ordersPooled: 4, feesSavedInr: 120 },
  } as unknown as User;

  function makeOrderDoc(overrides: Partial<OrderHistory> = {}): OrderHistory {
    return {
      _id: new Types.ObjectId(),
      userId,
      groupRef: new Types.ObjectId().toHexString(),
      closedAt: new Date('2026-12-07T18:40:00.000Z'),
      platform: 'blinkit',
      origin: 'match',
      groupSize: 3,
      role: 'joiner',
      cartValueInr: 80,
      shareInr: 34,
      feeSavedInr: 30,
      coMembers: ['Neha', 'Kunal'],
      ...overrides,
    };
  }

  it('lists orders newest first with nextBefore cursor and totals from user.stats', async () => {
    const first = makeOrderDoc({ closedAt: new Date('2026-12-08T10:00:00.000Z') });
    const second = makeOrderDoc({ closedAt: new Date('2026-12-07T10:00:00.000Z') });
    const extra = makeOrderDoc({ closedAt: new Date('2026-12-06T10:00:00.000Z') });
    const model = makeOrderModel([first, second, extra]);

    const service = new OrdersService(model as never);
    const page = await service.listForUser(user, undefined, 2);

    expect(model.sort).toHaveBeenCalledWith({ closedAt: -1, _id: -1 });
    expect(model.limit).toHaveBeenCalledWith(3);
    expect(page.items).toHaveLength(2);
    expect(page.items[0]?.id).toBe(first._id.toHexString());
    expect(page.items[0]?.coMembers).toEqual(['Neha', 'Kunal']);
    expect(page.nextBefore).toBe(`${second.closedAt.getTime()}_${second._id.toHexString()}`);
    expect(page.totals).toEqual({ ordersPooled: 4, feesSavedInr: 120 });
  });

  it('returns nextBefore: null when there are no more items', async () => {
    const doc = makeOrderDoc();
    const model = makeOrderModel([doc]);

    const service = new OrdersService(model as never);
    const page = await service.listForUser(user, undefined, 20);

    expect(page.items).toHaveLength(1);
    expect(page.nextBefore).toBeNull();
  });

  it('applies cursor filter when before is provided', async () => {
    const cursorId = new Types.ObjectId();
    const closedAtMs = new Date('2026-12-07T10:00:00.000Z').getTime();
    const model = makeOrderModel([]);

    const service = new OrdersService(model as never);
    await service.listForUser(user, `${closedAtMs}_${cursorId.toHexString()}`, 10);

    expect(model.find).toHaveBeenCalledWith({
      userId,
      $or: [
        { closedAt: { $lt: new Date(closedAtMs) } },
        { closedAt: new Date(closedAtMs), _id: { $lt: cursorId } },
      ],
    });
  });

  it('rejects malformed before cursor with VALIDATION_FAILED', async () => {
    const model = makeOrderModel([]);
    const service = new OrdersService(model as never);

    await expect(service.listForUser(user, 'not-a-cursor')).rejects.toMatchObject({
      code: 'VALIDATION_FAILED',
    });
    await expect(service.listForUser(user, 'not-a-cursor')).rejects.toBeInstanceOf(AppException);
  });
});
