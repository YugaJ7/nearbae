import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { NearbyFanout } from '../../realtime/nearby-fanout';
import { RealtimeModule } from '../../realtime/realtime.module';
import { INTENT_EVENTS } from '../intent-events.port';
import { INTENT_MODEL, IntentSchema } from '../intent.schema';
import {
  INTENT_EXPIRY_NOTICE_MODEL,
  IntentExpiryNoticeSchema,
} from './intent-expiry-notice.schema';
import { IntentExpirySweeper } from './intent-expiry.sweeper';

/** Periodic in-process sweeper for expiring intents and sending 5-minute expiry notices. */
@Module({
  imports: [
    RealtimeModule,
    MongooseModule.forFeature([
      { name: INTENT_MODEL, schema: IntentSchema },
      { name: INTENT_EXPIRY_NOTICE_MODEL, schema: IntentExpiryNoticeSchema },
    ]),
  ],
  providers: [IntentExpirySweeper, { provide: INTENT_EVENTS, useExisting: NearbyFanout }],
  exports: [IntentExpirySweeper],
})
export class IntentExpiryModule {}
