import { Body, Controller, HttpCode, HttpStatus, Param, Patch, Post, Put } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { ApiNoContentResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { type Model, Types } from 'mongoose';

import { CheckRevoked, CurrentIdentity } from '../../auth/auth.decorators';
import { AppException } from '../../common/errors/app-exception';
import type { VerifiedIdentity } from '../../firebase/identity-verifier';
import type { NearbyAuthor } from '../../nearby/nearby.mapper';
import { OnboardingGate } from '../../users/onboarding-gate';
import { USER_MODEL, type User } from '../../users/user.schema';
import type { Group } from '../group.schema';
import { GroupDto, toGroupDto } from '../groups.mapper';
import {
  MeetingPointRequestDto,
  MyItemsRequestDto,
  PaymentMarkRequestDto,
} from './group-actions.dto';
import { GroupActionsService } from './group-actions.service';

const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;

function parseObjectId(raw: string, field: string): Types.ObjectId {
  if (!OBJECT_ID_PATTERN.test(raw)) {
    throw new AppException(
      'VALIDATION_FAILED',
      `${field} must be a 24-character hex ObjectId`,
      HttpStatus.BAD_REQUEST,
    );
  }
  return new Types.ObjectId(raw);
}

/** REST endpoints for active group member and host actions (ADR 0034). */
@ApiTags('groups')
@Controller('groups')
export class GroupActionsController {
  constructor(
    private readonly actions: GroupActionsService,
    private readonly gate: OnboardingGate,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  @Post(':groupId/host')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'becomeHost', summary: 'Become host' })
  @ApiOkResponse({ type: GroupDto })
  async becomeHost(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.becomeHost(user, parseObjectId(groupId, 'groupId'));
    return this.mapGroup(group);
  }

  @Patch(':groupId/meeting-point')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'setMeetingPoint',
    summary: 'Set the public meeting point (text only)',
  })
  @ApiOkResponse({ type: GroupDto })
  async setMeetingPoint(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Body() body: MeetingPointRequestDto,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.setMeetingPoint(user, parseObjectId(groupId, 'groupId'), body);
    return this.mapGroup(group);
  }

  @Put(':groupId/members/me/items')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'setMyItems',
    summary: 'Replace my item list and optional share',
  })
  @ApiOkResponse({ type: GroupDto })
  async setMyItems(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Body() body: MyItemsRequestDto,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.setMyItems(user, parseObjectId(groupId, 'groupId'), body);
    return this.mapGroup(group);
  }

  @Post(':groupId/members/me/payment')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'markMyPayment',
    summary: 'Joiner: I paid by UPI, or I will pay cash',
  })
  @ApiOkResponse({ type: GroupDto })
  async markMyPayment(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Body() body: PaymentMarkRequestDto,
  ): Promise<GroupDto> {
    if (body.method === 'upi' && body.status !== 'sent') {
      throw new AppException(
        'VALIDATION_FAILED',
        'UPI payment requires status: sent',
        HttpStatus.BAD_REQUEST,
      );
    }
    if (body.method === 'cash' && body.status !== undefined) {
      throw new AppException(
        'VALIDATION_FAILED',
        'Cash payment must omit status',
        HttpStatus.BAD_REQUEST,
      );
    }
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.markMyPayment(
      user,
      parseObjectId(groupId, 'groupId'),
      body.method,
    );
    return this.mapGroup(group);
  }

  @Post(':groupId/members/:userId/payment/confirm')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'confirmPayment',
    summary: 'Host: payment received / cash agreed',
  })
  @ApiOkResponse({ type: GroupDto })
  async confirmPayment(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Param('userId') userId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.confirmPayment(
      user,
      parseObjectId(groupId, 'groupId'),
      parseObjectId(userId, 'userId'),
    );
    return this.mapGroup(group);
  }

  @Post(':groupId/members/:userId/payment/reject')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'rejectPayment',
    summary: 'Host: not received yet / cash not OK',
  })
  @ApiOkResponse({ type: GroupDto })
  async rejectPayment(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Param('userId') userId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.rejectPayment(
      user,
      parseObjectId(groupId, 'groupId'),
      parseObjectId(userId, 'userId'),
    );
    return this.mapGroup(group);
  }

  @Post(':groupId/members/:userId/payment/remind')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'remindPayment',
    summary: 'Host: send a payment reminder push to a joiner',
  })
  @ApiNoContentResponse({ description: 'Reminder push sent.' })
  async remindPayment(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Param('userId') userId: string,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.actions.remindPayment(
      user,
      parseObjectId(groupId, 'groupId'),
      parseObjectId(userId, 'userId'),
    );
  }

  @Post(':groupId/items/:userId/unavailable')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'markItemUnavailable',
    summary: "Host: a joiner's item is out of stock",
  })
  @ApiOkResponse({ type: GroupDto })
  async markItemUnavailable(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Param('userId') userId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.markItemUnavailable(
      user,
      parseObjectId(groupId, 'groupId'),
      parseObjectId(userId, 'userId'),
    );
    return this.mapGroup(group);
  }

  @Post(':groupId/order-placed')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'markOrderPlaced',
    summary: 'Host: order placed in the platform app',
  })
  @ApiOkResponse({ type: GroupDto })
  async markOrderPlaced(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.markOrderPlaced(user, parseObjectId(groupId, 'groupId'));
    return this.mapGroup(group);
  }

  @Post(':groupId/received')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'markReceived',
    summary: 'I received my items',
  })
  @ApiOkResponse({ type: GroupDto })
  async markReceived(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
  ): Promise<GroupDto> {
    const user = await this.gate.requireActiveUser(identity);
    const group = await this.actions.markReceived(user, parseObjectId(groupId, 'groupId'));
    return this.mapGroup(group);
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
