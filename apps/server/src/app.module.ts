import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { MongooseModule } from '@nestjs/mongoose';
import { ThrottlerModule, minutes } from '@nestjs/throttler';
import { LoggerModule } from 'nestjs-pino';

import { AccountModule } from './account/account.module';
import { AdminSafetyModule } from './admin/admin-safety.module';
import { AppConfigModule } from './app-config/app-config.module';
import { AuthModule } from './auth/auth.module';
import { IP_THROTTLER, USER_THROTTLER } from './common/http/throttler.guards';
import { buildLoggerParams } from './common/logging/logger.config';
import { EnvConfigModule, type EnvService } from './config/env.config';
import { devModules, featureModules } from './config/features';
import { IndexBuilder } from './database/index-builder';
import { DevicesModule } from './devices/devices.module';
import { FirebaseAdminModule } from './firebase/firebase-admin.module';
import { GroupActionsModule } from './groups/actions/group-actions.module';
import { GroupLifecycleModule } from './groups/lifecycle/group-lifecycle.module';
import { GroupsModule } from './groups/groups.module';
import { MessagesModule } from './messages/messages.module';
import { OrdersModule } from './orders/orders.module';
import { RatingsModule } from './ratings/ratings.module';
import { HealthModule } from './health/health.module';
import { IntentExpiryModule } from './intents/expiry/intent-expiry.module';
import { IntentsModule } from './intents/intents.module';
import { LegalModule } from './legal/legal.module';
import { MeModule } from './me/me.module';
import { NearbyModule } from './nearby/nearby.module';
import { NotificationsModule } from './notifications/notifications.module';
import { SafetyModule } from './safety/safety.module';
import { SessionModule } from './session/session.module';
import { UsersModule } from './users/users.module';
import { RequestsModule } from './requests/requests.module';

/** Per-IP limit applied before any authentication (ADR 0025 rule 5). */
const IP_LIMIT_PER_MINUTE = 120;
/** Per-user limit applied after authentication (ADR 0025 rule 5). */
const USER_LIMIT_PER_MINUTE = 60;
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
      throttlers: [
        { name: IP_THROTTLER, ttl: minutes(1), limit: IP_LIMIT_PER_MINUTE },
        { name: USER_THROTTLER, ttl: minutes(1), limit: USER_LIMIT_PER_MINUTE },
      ],
    }),
    MongooseModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: EnvService) => ({
        uri: config.get('MONGODB_URI', { infer: true }),
        serverSelectionTimeoutMS: SERVER_SELECTION_TIMEOUT_MS,
        // Mongoose builds indexes on connect, except in production, where IndexBuilder does it.
        autoIndex: config.get('NODE_ENV', { infer: true }) !== 'production',
      }),
    }),
    FirebaseAdminModule,
    AuthModule,
    HealthModule,
    AppConfigModule,
    UsersModule,
    ...featureModules(process.env.CIRCLES_ENABLED === 'true'),
    ...devModules(process.env.ENABLE_DEV_ROUTES === 'true'),
    IntentsModule,
    IntentExpiryModule,
    NearbyModule,
    SessionModule,
    LegalModule,
    MeModule,
    DevicesModule,
    NotificationsModule,
    RequestsModule,
    GroupsModule,
    GroupActionsModule,
    GroupLifecycleModule,
    MessagesModule,
    OrdersModule,
    RatingsModule,
    SafetyModule,
    AccountModule,
    AdminSafetyModule,
  ],
  providers: [IndexBuilder],
})
export class AppModule {}
