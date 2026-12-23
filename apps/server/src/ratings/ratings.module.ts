import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { GroupsModule } from '../groups/groups.module';
import { USER_MODEL, UserSchema } from '../users/user.schema';
import { RatingsController } from './ratings.controller';
import { RatingsService } from './ratings.service';

/** Rating prompts and ratings (`GET`/`POST`/`DELETE /v1/me/rating-prompts`) (Phase 6, ADR 0034 #6). */
@Module({
  imports: [GroupsModule, MongooseModule.forFeature([{ name: USER_MODEL, schema: UserSchema }])],
  controllers: [RatingsController],
  providers: [RatingsService],
})
export class RatingsModule {}
