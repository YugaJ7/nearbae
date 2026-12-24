import { Inject, Injectable, Logger, type OnApplicationBootstrap } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectConnection } from '@nestjs/mongoose';
import type { Connection } from 'mongoose';

import type { EnvService } from '../config/env.config';

/**
 * Creates the indexes declared in the schemas when the production server starts (ADR 0035).
 * Mongoose does this itself elsewhere (`autoIndex`). Existing indexes are left alone and none are
 * dropped. It runs in the background: a failing index is logged and never stops the server.
 */
@Injectable()
export class IndexBuilder implements OnApplicationBootstrap {
  private readonly logger = new Logger(IndexBuilder.name);

  constructor(
    @InjectConnection() private readonly connection: Connection,
    @Inject(ConfigService) private readonly config: EnvService,
  ) {}

  onApplicationBootstrap(): void {
    if (this.config.get('NODE_ENV', { infer: true }) !== 'production') return;
    void this.build();
  }

  async build(): Promise<void> {
    const names = this.connection.modelNames();
    let failed = 0;
    for (const name of names) {
      try {
        await this.connection.model(name).createIndexes();
      } catch (error: unknown) {
        failed += 1;
        this.logger.error(
          {
            model: name,
            err: error instanceof Error ? error.name : 'unknown',
            code: codeOf(error),
          },
          'index creation failed',
        );
      }
    }
    this.logger.log({ models: names.length, failed }, 'database indexes checked');
  }
}

function codeOf(error: unknown): unknown {
  return typeof error === 'object' && error !== null && 'code' in error ? error.code : undefined;
}
