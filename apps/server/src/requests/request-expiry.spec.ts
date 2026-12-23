import { REQUEST_SWEEP_INTERVAL_MS, RequestExpiry } from './request-expiry';

describe('RequestExpiry', () => {
  beforeEach(() => {
    jest.useFakeTimers();
  });

  afterEach(() => {
    jest.useRealTimers();
  });

  it('fires expireDue when scheduled timer elapses', async () => {
    const expiry = new RequestExpiry();
    const expireDue = jest.fn().mockResolvedValue(['r1']);
    expiry.setHandler(expireDue);

    const now = Date.now();
    expiry.schedule('r1', new Date(now + 1000));
    // Re-scheduling the same id replaces the previous timer.
    expiry.schedule('r1', new Date(now + 2000));

    await jest.advanceTimersByTimeAsync(1500);
    expect(expireDue).not.toHaveBeenCalled();

    await jest.advanceTimersByTimeAsync(600);
    expect(expireDue).toHaveBeenCalledTimes(1);
    expiry.onModuleDestroy();
  });

  it('runs periodic sweeper and skips overlapping sweeps while running', async () => {
    const expiry = new RequestExpiry();
    let resolveFirst!: (val: readonly unknown[]) => void;
    const firstPromise = new Promise<readonly unknown[]>((resolve) => {
      resolveFirst = resolve;
    });
    const expireDue = jest.fn().mockReturnValueOnce(firstPromise).mockResolvedValue([]);
    expiry.setHandler(expireDue);
    expiry.onModuleInit();

    const sweepPromise = expiry.sweep(new Date());
    // Overlapping sweep while first is still running returns 0 immediately.
    await expect(expiry.sweep(new Date())).resolves.toBe(0);
    expect(expireDue).toHaveBeenCalledTimes(1);

    resolveFirst(['r1']);
    await expect(sweepPromise).resolves.toBe(1);

    // Periodic interval triggers sweep.
    await jest.advanceTimersByTimeAsync(REQUEST_SWEEP_INTERVAL_MS);
    expect(expireDue).toHaveBeenCalledTimes(2);

    expiry.onModuleDestroy();
  });

  it('catches errors in sweep and clears all timers on destroy', async () => {
    const expiry = new RequestExpiry();
    const expireDue = jest.fn().mockRejectedValue(new Error('db down'));
    expiry.setHandler(expireDue);
    expiry.onModuleInit();
    expiry.schedule('r2', new Date(Date.now() + 5000));

    await expect(expiry.sweep(new Date())).resolves.toBe(0);

    expiry.onModuleDestroy();
    await jest.advanceTimersByTimeAsync(REQUEST_SWEEP_INTERVAL_MS * 2);
    expect(expireDue).toHaveBeenCalledTimes(1);
  });
});
