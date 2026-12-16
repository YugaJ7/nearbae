import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

import { APP_CHECK_ENFORCE } from '../auth/app-check.guard';
import type { EnvService } from '../config/env.config';
import { NearbyVisibilityModule } from '../nearby/visibility/nearby-visibility.module';
import { UsersModule } from '../users/users.module';
import { SocketConnectionRegistry } from './auth/socket-connection-registry';
import { HANDSHAKE_CLOCK, SocketHandshakeAuthenticator } from './auth/socket-handshake';
import { NearbyFanout } from './nearby-fanout';
import { RealtimeEmitter } from './realtime-emitter';
import { RealtimeGateway } from './realtime.gateway';

/** Socket.IO `/v1` realtime gateway, emitter, and nearby fan-out. */
@Module({
  imports: [UsersModule, NearbyVisibilityModule],
  providers: [
    SocketConnectionRegistry,
    SocketHandshakeAuthenticator,
    { provide: HANDSHAKE_CLOCK, useValue: (): number => Date.now() },
    {
      provide: APP_CHECK_ENFORCE,
      inject: [ConfigService],
      useFactory: (config: EnvService): boolean => config.get('APP_CHECK_ENFORCE', { infer: true }),
    },
    RealtimeEmitter,
    NearbyFanout,
    RealtimeGateway,
  ],
  exports: [NearbyFanout, RealtimeEmitter, SocketConnectionRegistry, RealtimeGateway],
})
export class RealtimeModule {}
