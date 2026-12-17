import { Controller, Get, HttpStatus, Param } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { type Model, Types } from 'mongoose';

import { CurrentIdentity } from '../auth/auth.decorators';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { NearbyAuthor } from '../nearby/nearby.mapper';
import { OnboardingGate } from '../users/onboarding-gate';
import { USER_MODEL, type User } from '../users/user.schema';
import { GroupDto, toGroupDto } from './groups.mapper';
import { GroupsService } from './groups.service';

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

/** REST endpoints for reading groups (`GET /v1/groups/:groupId`). */
@ApiTags('groups')
@Controller('groups')
export class GroupsController {
  constructor(
    private readonly groupsService: GroupsService,
    private readonly gate: OnboardingGate,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  @Get(':groupId')
  @ApiOperation({ operationId: 'getGroup', summary: 'Full group snapshot' })
  @ApiOkResponse({ type: GroupDto })
  async getGroup(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.groupsService.getForMember(user, parseObjectId(groupId));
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
