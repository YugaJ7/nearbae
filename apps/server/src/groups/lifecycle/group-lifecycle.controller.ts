import { Body, Controller, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import {
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { type Model, Types } from 'mongoose';

import { CheckRevoked, CurrentIdentity } from '../../auth/auth.decorators';
import { AppException } from '../../common/errors/app-exception';
import type { VerifiedIdentity } from '../../firebase/identity-verifier';
import { IntentDto } from '../../intents/intents.dto';
import type { NearbyAuthor } from '../../nearby/nearby.mapper';
import { OnboardingGate } from '../../users/onboarding-gate';
import { USER_MODEL, type User } from '../../users/user.schema';
import type { Group } from '../group.schema';
import { GroupDto, toGroupDto } from '../groups.mapper';
import { FindMoreService } from './find-more.service';
import { FindMoreRequestDto } from './group-lifecycle.dto';
import { GroupLifecycleService } from './group-lifecycle.service';

const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;

function parseObjectId(raw: string): Types.ObjectId {
  if (!OBJECT_ID_PATTERN.test(raw)) {
    throw new AppException(
      'VALIDATION_FAILED',
      'groupId must be a 24-character hex ObjectId',
      HttpStatus.BAD_REQUEST,
    );
  }
  return new Types.ObjectId(raw);
}

/** REST endpoints for group lifecycle: leave, close, find-more (ADR 0034 #9–#11). */
@ApiTags('groups')
@Controller('groups')
export class GroupLifecycleController {
  constructor(
    private readonly lifecycle: GroupLifecycleService,
    private readonly findMoreService: FindMoreService,
    private readonly gate: OnboardingGate,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  @Post(':groupId/leave')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'leaveGroup', summary: 'Leave the group' })
  @ApiOkResponse({ type: GroupDto })
  async leaveGroup(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.lifecycle.leaveGroup(user, parseObjectId(groupId));
    return this.mapGroup(group);
  }

  @Post(':groupId/close')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'closeGroup',
    summary: 'Member: close a group that has no host (before order placed)',
  })
  @ApiNoContentResponse()
  async closeGroup(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.lifecycle.closeGroup(user, parseObjectId(groupId));
  }

  @Post(':groupId/find-more')
  @CheckRevoked()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    operationId: 'findMore',
    summary: 'Member: re-post my intent for this group (group < 4)',
  })
  @ApiCreatedResponse({ type: IntentDto })
  async findMore(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Body() body: FindMoreRequestDto,
  ): Promise<IntentDto> {
    const user = await this.gate.requireActiveUser(identity);
    return this.findMoreService.findMore(user, parseObjectId(groupId), body);
  }

  private async mapGroup(group: Group): Promise<GroupDto> {
    const userIds = group.members.map((m) => m.userId);
    const authors =
      userIds.length === 0
        ? []
        : await this.users
            .find({ _id: { $in: userIds } }, { name: 1, avatar: 1, stats: 1 })
            .lean<NearbyAuthor[]>()
            .exec();
    const authorsById = new Map(authors.map((a) => [a._id.toString(), a]));
    return toGroupDto(group, authorsById);
  }
}
