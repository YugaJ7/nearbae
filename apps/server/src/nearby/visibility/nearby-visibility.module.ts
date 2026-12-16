import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { INTENT_MODEL, IntentSchema } from '../../intents/intent.schema';
import { USER_MODEL, UserSchema } from '../../users/user.schema';
import { BLOCK_MODEL, BlockSchema } from './block.schema';
import { MongoBlockLookup } from './mongo-block-lookup';
import { NearbyVisibilityService } from './nearby-visibility.service';
import {
  BLOCK_LOOKUP,
  GROUP_PEER_LOOKUP,
  HIDDEN_TARGET_LOOKUP,
  NoGroupPeers,
  NoHiddenTargets,
} from './visibility.ports';

/**
 * Security core of nearby (Claude-owned): who may see whom. Phase 5 replaces HIDDEN_TARGET_LOOKUP and
 * Phase 6 replaces GROUP_PEER_LOOKUP; nothing else should re-implement these checks.
 */
@Module({
  imports: [
    MongooseModule.forFeature([
      { name: INTENT_MODEL, schema: IntentSchema },
      { name: USER_MODEL, schema: UserSchema },
      { name: BLOCK_MODEL, schema: BlockSchema },
    ]),
  ],
  providers: [
    NearbyVisibilityService,
    { provide: BLOCK_LOOKUP, useClass: MongoBlockLookup },
    { provide: GROUP_PEER_LOOKUP, useClass: NoGroupPeers },
    { provide: HIDDEN_TARGET_LOOKUP, useClass: NoHiddenTargets },
  ],
  exports: [NearbyVisibilityService, MongooseModule],
})
export class NearbyVisibilityModule {}
