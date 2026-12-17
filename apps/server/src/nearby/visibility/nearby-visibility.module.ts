import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { GROUP_MODEL, GroupSchema } from '../../groups/group.schema';
import { INTENT_MODEL, IntentSchema } from '../../intents/intent.schema';
import { REQUEST_MODEL, RequestSchema } from '../../requests/request.schema';
import { USER_MODEL, UserSchema } from '../../users/user.schema';
import { BLOCK_MODEL, BlockSchema } from './block.schema';
import { MongoBlockLookup } from './mongo-block-lookup';
import { MongoGroupPeerLookup } from './mongo-group-peer-lookup';
import { MongoHiddenTargetLookup } from './mongo-hidden-target-lookup';
import { NearbyEntriesService } from './nearby-entries.service';
import { NearbyVisibilityService } from './nearby-visibility.service';
import { BLOCK_LOOKUP, GROUP_PEER_LOOKUP, HIDDEN_TARGET_LOOKUP } from './visibility.ports';

/**
 * Security core of nearby (Claude-owned): who may see whom. Nothing else should re-implement these checks.
 */
@Module({
  imports: [
    MongooseModule.forFeature([
      { name: INTENT_MODEL, schema: IntentSchema },
      { name: USER_MODEL, schema: UserSchema },
      { name: BLOCK_MODEL, schema: BlockSchema },
      { name: REQUEST_MODEL, schema: RequestSchema },
      { name: GROUP_MODEL, schema: GroupSchema },
    ]),
  ],
  providers: [
    NearbyVisibilityService,
    NearbyEntriesService,
    { provide: BLOCK_LOOKUP, useClass: MongoBlockLookup },
    { provide: GROUP_PEER_LOOKUP, useClass: MongoGroupPeerLookup },
    { provide: HIDDEN_TARGET_LOOKUP, useClass: MongoHiddenTargetLookup },
  ],
  exports: [NearbyVisibilityService, NearbyEntriesService, MongooseModule],
})
export class NearbyVisibilityModule {}
