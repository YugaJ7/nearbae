import { Injectable, Logger, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';

/** Backstop sweep for timers lost to a restart or sleep (ADR 0032 #6). */
export const REQUEST_SWEEP_INTERVAL_MS = 5_000;
/** Lets the expiry land just after `expiresAt`, so `expiresAt <= now` holds. */
const TIMER_SLACK_MS = 50;

/**
 * Expires pending requests at `expiresAt`: one in-process timer per request plus a 5 s sweeper.
 * Both call the idempotent `RequestsService.expireDue`, so a double fire is harmless.
 */
@Injectable()
export class RequestExpiry implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(RequestExpiry.name);
  private readonly timers = new Map<string, NodeJS.Timeout>();
  private sweeper: NodeJS.Timeout | null = null;
  private sweeping = false;
  private expireDue: ((now: Date) => Promise<readonly unknown[]>) | null = null;

  /** Set once by `RequestsService` (avoids a constructor cycle). */
  setHandler(expireDue: (now: Date) => Promise<readonly unknown[]>): void {
    this.expireDue = expireDue;
  }

  onModuleInit(): void {
    this.sweeper = setInterval(() => {
      void this.sweep();
    }, REQUEST_SWEEP_INTERVAL_MS);
    this.sweeper.unref();
  }

  onModuleDestroy(): void {
    if (this.sweeper !== null) clearInterval(this.sweeper);
    this.sweeper = null;
    for (const timer of this.timers.values()) clearTimeout(timer);
    this.timers.clear();
  }

  /** Arms the timer for one new pending request. */
  schedule(requestId: string, expiresAt: Date): void {
    const delay = Math.max(0, expiresAt.getTime() - Date.now()) + TIMER_SLACK_MS;
    const timer = setTimeout(() => {
      this.timers.delete(requestId);
      void this.sweep();
    }, delay);
    timer.unref();
    const previous = this.timers.get(requestId);
    if (previous !== undefined) clearTimeout(previous);
    this.timers.set(requestId, timer);
  }

  async sweep(now: Date = new Date()): Promise<number> {
    if (this.sweeping || this.expireDue === null) return 0;
    this.sweeping = true;
    try {
      return (await this.expireDue(now)).length;
    } catch (error: unknown) {
      this.logger.warn({ err: String(error) }, 'request expiry sweep failed');
      return 0;
    } finally {
      this.sweeping = false;
    }
  }
}
