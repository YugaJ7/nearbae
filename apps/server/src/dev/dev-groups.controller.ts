import { Controller, HttpCode, HttpStatus, Param, Post, UseGuards } from '@nestjs/common';
import { ApiNoContentResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { Types } from 'mongoose';

import { AdminGuard } from '../admin/admin.guard';
import { CheckRevoked } from '../auth/auth.decorators';
import { AppException } from '../common/errors/app-exception';
import { GroupsService } from '../groups/groups.service';
import { IntentEventsHub } from '../requests/intent-events.hub';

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

/** Development-only group routes (`/v1/dev/groups`), mounted only when `ENABLE_DEV_ROUTES=true`. */
@ApiTags('dev')
@Controller('dev/groups')
@UseGuards(AdminGuard)
@CheckRevoked()
export class DevGroupsController {
  constructor(
    private readonly groups: GroupsService,
    private readonly intentEvents: IntentEventsHub,
  ) {}

  @Post(':groupId/close')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'devCloseGroup',
    summary: 'Close a group so its members can post again (dev only, until Phase 6 Leave)',
  })
  @ApiNoContentResponse({ description: 'Closed (also when it no longer existed).' })
  async close(@Param('groupId') groupId: string): Promise<void> {
    const closed = await this.groups.closeForDev(parseObjectId(groupId));
    // Same side effects as a stopped intent: nearby viewers drop it, its pending requests end
    // with `intent_ended`, and the owner's live strip ends (state-machines §2).
    for (const intent of closed?.endedIntents ?? []) {
      await this.intentEvents.onIntentStopped(intent);
    }
  }
}
