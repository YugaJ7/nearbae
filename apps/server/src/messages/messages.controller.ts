import { Body, Controller, Get, HttpStatus, Param, Post, Query, Res } from '@nestjs/common';
import { ApiCreatedResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import type { Response } from 'express';
import { Types } from 'mongoose';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import {
  ListMessagesQueryDto,
  MessageDto,
  MessagePageDto,
  OBJECT_ID_PATTERN,
  SendMessageRequestDto,
} from './messages.dto';
import { MessagesService } from './messages.service';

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

/** REST endpoints for group chat messages (`/v1/groups/:groupId/messages`). */
@ApiTags('groups')
@Controller('groups/:groupId/messages')
export class MessagesController {
  constructor(
    private readonly messagesService: MessagesService,
    private readonly gate: OnboardingGate,
  ) {}

  @Get()
  @ApiOperation({ operationId: 'listMessages', summary: 'Paged chat messages (newest first)' })
  @ApiOkResponse({ type: MessagePageDto })
  async listMessages(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Query() query: ListMessagesQueryDto,
  ): Promise<MessagePageDto> {
    const user = await this.gate.requireActiveUser(identity);
    const parsedGroupId = parseObjectId(groupId, 'groupId');
    const beforeId = query.before !== undefined ? parseObjectId(query.before, 'before') : undefined;
    return this.messagesService.list(user, parsedGroupId, beforeId, query.limit);
  }

  @Post()
  @CheckRevoked()
  @ApiOperation({ operationId: 'sendMessage', summary: 'Send a chat message' })
  @ApiOkResponse({
    type: MessageDto,
    description: 'Duplicate clientMessageId — the stored message.',
  })
  @ApiCreatedResponse({
    type: MessageDto,
    description: 'Message stored and broadcast (message.created).',
  })
  async sendMessage(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('groupId') groupId: string,
    @Body() body: SendMessageRequestDto,
    @Res({ passthrough: true }) res: Response,
  ): Promise<MessageDto> {
    const user = await this.gate.requireActiveUser(identity);
    const result = await this.messagesService.send(
      user,
      parseObjectId(groupId, 'groupId'),
      body.clientMessageId,
      body.body,
    );
    res.status(result.created ? HttpStatus.CREATED : HttpStatus.OK);
    return result.message;
  }
}
