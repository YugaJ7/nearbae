import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { APP_GUARD } from '@nestjs/core';

import { MIN_SUPPORTED_VERSION } from '../app-config/app-config.defaults';
import { IpThrottlerGuard, UserThrottlerGuard } from '../common/http/throttler.guards';
import type { EnvService } from '../config/env.config';
import { APP_CHECK_ENFORCE, AppCheckGuard } from './app-check.guard';
import { AppVersionGuard, MIN_APP_VERSION } from './app-version.guard';
import { FirebaseAuthGuard } from './firebase-auth.guard';

/**
 * Global request pipeline (SPEC §6.2, ADR 0025). Nest runs APP_GUARDs in this order:
 * IP throttle → app version → App Check → ID token → per-user throttle.
 */
@Module({
  providers: [
    {
      provide: APP_CHECK_ENFORCE,
      inject: [ConfigService],
      useFactory: (config: EnvService): boolean => config.get('APP_CHECK_ENFORCE', { infer: true }),
    },
    { provide: MIN_APP_VERSION, useValue: MIN_SUPPORTED_VERSION.android },
    { provide: APP_GUARD, useClass: IpThrottlerGuard },
    { provide: APP_GUARD, useClass: AppVersionGuard },
    { provide: APP_GUARD, useClass: AppCheckGuard },
    { provide: APP_GUARD, useClass: FirebaseAuthGuard },
    { provide: APP_GUARD, useClass: UserThrottlerGuard },
  ],
})
export class AuthModule {}
