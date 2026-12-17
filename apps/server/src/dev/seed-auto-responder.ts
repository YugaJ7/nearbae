import {
  Inject,
  Injectable,
  Logger,
  type OnModuleDestroy,
  type OnModuleInit,
  Optional,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { RequestAcceptService } from '../requests/request-accept.service';
import { REQUEST_MODEL, type Request } from '../requests/request.schema';
import { RequestsService } from '../requests/requests.service';
import { USER_MODEL, type User } from '../users/user.schema';
import type { DevAutoRespondDto } from './dev-seed.dto';

export const SEED_AUTO_RESPOND_POLL_MS = 1_000;
export const SEED_RNG = Symbol('SEED_RNG');

const DEFAULT_MIN_DELAY_S = 5;
const DEFAULT_MAX_DELAY_S = 40;
const DEFAULT_ACCEPT_RATIO = 0.5;

export interface ResolvedAutoRespond {
  readonly minDelayS: number;
  readonly maxDelayS: number;
  readonly acceptRatio: number;
}

interface PlannedResponse {
  readonly dueAt: Date;
  readonly accept: boolean;
}

/**
 * Polls pending requests addressed to `isSeed` users and automatically accepts or declines
 * them after a randomized delay configured via `POST /v1/dev/seed`.
 */
@Injectable()
export class SeedAutoResponder implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(SeedAutoResponder.name);
  private readonly configs = new Map<string, ResolvedAutoRespond>();
  private readonly plans = new Map<string, PlannedResponse>();
  private poller: NodeJS.Timeout | null = null;
  private ticking = false;

  constructor(
    @InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    private readonly requestsService: RequestsService,
    private readonly acceptService: RequestAcceptService,
    @Optional() @Inject(SEED_RNG) private readonly rng: () => number = Math.random,
  ) {}

  onModuleInit(): void {
    this.poller = setInterval(() => {
      this.tick().catch((error: unknown) => {
        this.logger.warn({ err: String(error) }, 'seed auto-respond poll failed');
      });
    }, SEED_AUTO_RESPOND_POLL_MS);
    this.poller.unref();
  }

  onModuleDestroy(): void {
    if (this.poller !== null) {
      clearInterval(this.poller);
      this.poller = null;
    }
  }

  configure(userIds: readonly string[], cfg: DevAutoRespondDto | undefined): void {
    if (cfg === undefined || cfg.enabled === false) {
      return;
    }
    const maxDelayS = cfg.maxDelayS ?? DEFAULT_MAX_DELAY_S;
    const rawMinDelayS = cfg.minDelayS ?? DEFAULT_MIN_DELAY_S;
    const resolved: ResolvedAutoRespond = {
      minDelayS: rawMinDelayS > maxDelayS ? maxDelayS : rawMinDelayS,
      maxDelayS,
      acceptRatio: cfg.acceptRatio ?? DEFAULT_ACCEPT_RATIO,
    };
    for (const userId of userIds) {
      this.configs.set(userId, resolved);
    }
  }

  reset(): void {
    this.configs.clear();
    this.plans.clear();
  }

  async tick(now: Date = new Date()): Promise<void> {
    if (this.ticking || this.configs.size === 0) {
      return;
    }
    this.ticking = true;
    try {
      const targetUserIds = [...this.configs.keys()].map((id) => new Types.ObjectId(id));
      const pending = await this.requests
        .find({ toUserId: { $in: targetUserIds }, status: 'pending' })
        .lean<Request[]>()
        .exec();

      const pendingIds = new Set(pending.map((req) => req._id.toHexString()));
      for (const plannedId of this.plans.keys()) {
        if (!pendingIds.has(plannedId)) {
          this.plans.delete(plannedId);
        }
      }

      for (const req of pending) {
        const requestId = req._id.toHexString();
        const cfg = this.configs.get(req.toUserId.toHexString());
        if (cfg === undefined) {
          continue;
        }
        let plan = this.plans.get(requestId);
        if (plan === undefined) {
          const delayS =
            cfg.minDelayS + Math.floor(this.rng() * (cfg.maxDelayS - cfg.minDelayS + 1));
          plan = {
            dueAt: new Date(req.createdAt.getTime() + delayS * 1_000),
            accept: this.rng() < cfg.acceptRatio,
          };
          this.plans.set(requestId, plan);
        }

        if (plan.dueAt <= now) {
          await this.executePlan(req, requestId, plan, now);
        }
      }
    } finally {
      this.ticking = false;
    }
  }

  private async executePlan(
    req: Request,
    requestId: string,
    plan: PlannedResponse,
    now: Date,
  ): Promise<void> {
    try {
      const user = await this.users.findById(req.toUserId).lean<User>().exec();
      if (user === null) {
        this.logger.warn({ requestId, code: 'USER_NOT_FOUND' }, 'seed auto-respond skipped');
        return;
      }
      if (plan.accept) {
        await this.acceptService.accept(user, req._id, now);
      } else {
        await this.requestsService.decline(user, req._id, now);
      }
    } catch (error: unknown) {
      const code = error instanceof AppException ? error.code : 'UNKNOWN';
      this.logger.warn({ requestId, code }, 'seed auto-respond failed');
    } finally {
      this.plans.delete(requestId);
    }
  }
}
