import { Body, Controller, Get, HttpCode, HttpStatus, Param, Post, Query } from '@nestjs/common';
import { ApiCreatedResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, Types } from 'mongoose';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { toGroupDto } from '../groups/groups.mapper';
import { INTENT_MODEL, type Intent } from '../intents/intent.schema';
import type { NearbyAuthor } from '../nearby/nearby.mapper';
import { OnboardingGate } from '../users/onboarding-gate';
import { USER_MODEL, type User } from '../users/user.schema';
import { RequestAcceptService } from './request-accept.service';
import type { Request } from './request.schema';
import {
  ListRequestsQueryDto,
  RequestAcceptedDto,
  RequestCreateRequestDto,
  RequestDto,
  RequestListResponseDto,
} from './requests.dto';
import { type ReceiverIntentSummary, toRequestDto } from './requests.mapper';
import { RequestsService } from './requests.service';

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

/** REST endpoints for sending, listing, reading, accepting, declining, and cancelling requests. */
@ApiTags('requests')
@Controller('requests')
export class RequestsController {
  constructor(
    private readonly requestsService: RequestsService,
    private readonly acceptService: RequestAcceptService,
    private readonly gate: OnboardingGate,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
  ) {}

  @Post()
  @CheckRevoked()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    operationId: 'sendRequest',
    summary: 'Send a 60-second request to a nearby intent',
  })
  @ApiCreatedResponse({ type: RequestDto })
  async sendRequest(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: RequestCreateRequestDto,
  ): Promise<RequestDto> {
    const user = await this.gate.requireOnboardedUser(identity);
    const created = await this.requestsService.send(user, new Types.ObjectId(body.toIntentId));
    return this.mapOne(created);
  }

  @Get()
  @ApiOperation({ operationId: 'listRequests', summary: 'My incoming or outgoing requests' })
  @ApiOkResponse({ type: RequestListResponseDto })
  async listRequests(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Query() query: ListRequestsQueryDto,
  ): Promise<RequestListResponseDto> {
    const user = await this.gate.requireActiveUser(identity);
    const list = await this.requestsService.list(user, query.direction, query.status);
    return { items: await this.mapMany(list) };
  }

  @Get(':requestId')
  @ApiOperation({ operationId: 'getRequest', summary: 'One request (sender or receiver only)' })
  @ApiOkResponse({ type: RequestDto })
  async getRequest(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('requestId') requestId: string,
  ): Promise<RequestDto> {
    const user = await this.gate.requireActiveUser(identity);
    const found = await this.requestsService.getForUser(
      user,
      parseObjectId(requestId, 'requestId'),
    );
    return this.mapOne(found);
  }

  @Post(':requestId/accept')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'acceptRequest', summary: 'Accept (receiver)' })
  @ApiOkResponse({ type: RequestAcceptedDto })
  async acceptRequest(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('requestId') requestId: string,
  ): Promise<RequestAcceptedDto> {
    const user = await this.gate.requireOnboardedUser(identity);
    const outcome = await this.acceptService.accept(user, parseObjectId(requestId, 'requestId'));

    const userIds = [
      outcome.request.fromUserId,
      outcome.request.toUserId,
      ...outcome.group.members.map((m) => m.userId),
    ];
    const [authorsById, receiverIntentsById] = await Promise.all([
      this.loadAuthors(userIds),
      this.loadReceiverIntents([outcome.request.toIntentId]),
    ]);

    return {
      request: toRequestDto(outcome.request, authorsById, receiverIntentsById),
      group: toGroupDto(outcome.group, authorsById),
    };
  }

  @Post(':requestId/decline')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'declineRequest', summary: 'Decline (receiver)' })
  @ApiOkResponse({ type: RequestDto })
  async declineRequest(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('requestId') requestId: string,
  ): Promise<RequestDto> {
    const user = await this.gate.requireActiveUser(identity);
    const declined = await this.requestsService.decline(
      user,
      parseObjectId(requestId, 'requestId'),
    );
    return this.mapOne(declined);
  }

  @Post(':requestId/cancel')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ operationId: 'cancelRequest', summary: 'Withdraw (sender)' })
  @ApiOkResponse({ type: RequestDto })
  async cancelRequest(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('requestId') requestId: string,
  ): Promise<RequestDto> {
    const user = await this.gate.requireActiveUser(identity);
    const cancelled = await this.requestsService.cancel(
      user,
      parseObjectId(requestId, 'requestId'),
    );
    return this.mapOne(cancelled);
  }

  private async mapOne(req: Request): Promise<RequestDto> {
    const [mapped] = await this.mapMany([req]);
    if (mapped === undefined) throw new Error('mapMany returned empty for single request');
    return mapped;
  }

  private async mapMany(list: readonly Request[]): Promise<RequestDto[]> {
    if (list.length === 0) return [];
    const userIds = list.flatMap((r) => [r.fromUserId, r.toUserId]);
    const intentIds = list.map((r) => r.toIntentId);
    const [authorsById, receiverIntentsById] = await Promise.all([
      this.loadAuthors(userIds),
      this.loadReceiverIntents(intentIds),
    ]);
    return list.map((r) => toRequestDto(r, authorsById, receiverIntentsById));
  }

  private async loadAuthors(
    userIds: readonly Types.ObjectId[],
  ): Promise<Map<string, NearbyAuthor>> {
    if (userIds.length === 0) return new Map();
    const authors = await this.users
      .find({ _id: { $in: userIds } }, { name: 1, avatar: 1, stats: 1 })
      .lean<NearbyAuthor[]>()
      .exec();
    return new Map(authors.map((a) => [a._id.toString(), a]));
  }

  private async loadReceiverIntents(
    intentIds: readonly Types.ObjectId[],
  ): Promise<Map<string, ReceiverIntentSummary>> {
    if (intentIds.length === 0) return new Map();
    const docs = await this.intents
      .find({ _id: { $in: intentIds } }, { cartValueInr: 1, freeDeliveryThresholdInr: 1 })
      .lean<ReceiverIntentSummary[]>()
      .exec();
    return new Map(docs.map((d) => [d._id.toString(), d]));
  }
}
