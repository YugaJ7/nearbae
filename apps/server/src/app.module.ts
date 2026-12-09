import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';
import { MongooseModule } from '@nestjs/mongoose';
import { ThrottlerGuard, ThrottlerModule, minutes } from '@nestjs/throttler';
import { LoggerModule } from 'nestjs-pino';

import { AppConfigModule } from './app-config/app-config.module';
import { buildLoggerParams } from './common/logging/logger.config';
import { EnvConfigModule, type EnvService } from './config/env.config';
import { FirebaseAdminModule } from './firebase/firebase-admin.module';
import { HealthModule } from './health/health.module';

/** Per-IP limit applied before any authentication (ADR 0025 rule 5). */
const IP_LIMIT_PER_MINUTE = 120;
/** Fail a query fast instead of the driver's 30 s default when Atlas is unreachable. */
const SERVER_SELECTION_TIMEOUT_MS = 10_000;

@Module({
  imports: [
    EnvConfigModule,
    LoggerModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: EnvService) =>
        buildLoggerParams({
          NODE_ENV: config.get('NODE_ENV', { infer: true }),
          LOG_LEVEL: config.get('LOG_LEVEL', { infer: true }),
        }),
    }),
    ThrottlerModule.forRoot({
      throttlers: [{ name: 'default', ttl: minutes(1), limit: IP_LIMIT_PER_MINUTE }],
    }),
    MongooseModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: EnvService) => ({
        uri: config.get('MONGODB_URI', { infer: true }),
        serverSelectionTimeoutMS: SERVER_SELECTION_TIMEOUT_MS,
        // Indexes are built at startup locally; in production they are created deliberately.
        autoIndex: config.get('NODE_ENV', { infer: true }) !== 'production',
      }),
    }),
    FirebaseAdminModule,
    HealthModule,
    AppConfigModule,
  ],
  providers: [{ provide: APP_GUARD, useClass: ThrottlerGuard }],
})
export class AppModule {}
