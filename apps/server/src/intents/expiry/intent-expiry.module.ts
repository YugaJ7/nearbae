import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { RealtimeModule } from '../../realtime/realtime.module';
import { INTENT_EVENTS } from '../intent-events.port';
import { INTENT_MODEL, IntentSchema } from '../intent.schema';
import {
  INTENT_EXPIRY_NOTICE_MODEL,
  IntentExpiryNoticeSchema,
} from './intent-expiry-notice.schema';
import { IntentExpirySweeper } from './intent-expiry.sweeper';
import { IntentEventsHub } from '../../requests/intent-events.hub';
import { RequestsModule } from '../../requests/requests.module';

/** Periodic in-process sweeper for expiring intents and sending 5-minute expiry notices. */
@Module({
  imports: [
    RealtimeModule,
    RequestsModule,
    MongooseModule.forFeature([
      { name: INTENT_MODEL, schema: IntentSchema },
      { name: INTENT_EXPIRY_NOTICE_MODEL, schema: IntentExpiryNoticeSchema },
    ]),
  ],
  providers: [IntentExpirySweeper, { provide: INTENT_EVENTS, useExisting: IntentEventsHub }],
  exports: [IntentExpirySweeper],
})
export class IntentExpiryModule {}
