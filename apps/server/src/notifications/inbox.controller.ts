import { Body, Controller, Get, HttpCode, HttpStatus, Post, Query } from '@nestjs/common';
import { ApiNoContentResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import { ListNotificationsQueryDto, MarkReadRequestDto, NotificationPageDto } from './inbox.dto';
import { InboxService } from './inbox.service';

/** The caller's notification inbox (`/v1/notifications`). */
@ApiTags('notifications')
@Controller('notifications')
export class InboxController {
  constructor(
    private readonly inbox: InboxService,
    private readonly gate: OnboardingGate,
  ) {}

  @Get()
  @ApiOperation({
    operationId: 'listNotifications',
    summary: 'Inbox (newest first, kept 30 days)',
  })
  @ApiOkResponse({ type: NotificationPageDto })
  async listNotifications(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Query() query: ListNotificationsQueryDto,
  ): Promise<NotificationPageDto> {
    const user = await this.gate.requireActiveUser(identity);
    return this.inbox.list(user._id, query.before, query.limit);
  }

  @Post('read')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'markNotificationsRead', summary: 'Mark inbox items read' })
  @ApiNoContentResponse({ description: 'Marked.' })
  async markNotificationsRead(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: MarkReadRequestDto,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.inbox.markRead(user._id, body);
  }
}
