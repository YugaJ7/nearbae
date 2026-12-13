import { Module } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';

import { UsersModule } from '../users/users.module';
import { CIRCLE_MODEL, CircleSchema } from './circle.schema';
import { CirclesController } from './circles.controller';
import { CirclesRepository } from './circles.repository';
import { CirclesService } from './circles.service';
import { MEMBERSHIP_MODEL, MembershipSchema } from './membership.schema';
import { CIRCLE_VERIFICATION } from './verification/circle-verification.port';
import { CircleVerificationService } from './verification/circle-verification.service';
import {
  CIRCLE_CREATION_MODEL,
  CircleCreationSchema,
  INVITE_ATTEMPT_MODEL,
  InviteAttemptSchema,
} from './verification/verification.schemas';

/** Circle search, creation, membership verification, leaving and invite links (`/v1/circles*`). */
@Module({
  imports: [
    UsersModule,
    MongooseModule.forFeature([
      { name: CIRCLE_MODEL, schema: CircleSchema },
      { name: MEMBERSHIP_MODEL, schema: MembershipSchema },
      { name: INVITE_ATTEMPT_MODEL, schema: InviteAttemptSchema },
      { name: CIRCLE_CREATION_MODEL, schema: CircleCreationSchema },
    ]),
  ],
  controllers: [CirclesController],
  providers: [
    CirclesRepository,
    CirclesService,
    { provide: CIRCLE_VERIFICATION, useClass: CircleVerificationService },
  ],
  exports: [CirclesService, CirclesRepository],
})
export class CirclesModule {}
