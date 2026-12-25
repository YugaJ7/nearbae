import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import {
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { Types } from 'mongoose';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import { parseObjectId } from '../common/http/object-id';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import { BlocksService } from './blocks.service';
import { ReportsService } from './reports.service';
import { BlockListDto, BlockRequestDto, ReportCreatedDto, ReportRequestDto } from './safety.dto';

/** Block and report other people (`/v1/blocks`, `/v1/reports`). */
@ApiTags('safety')
@Controller()
export class SafetyController {
  constructor(
    private readonly gate: OnboardingGate,
    private readonly blocks: BlocksService,
    private readonly reports: ReportsService,
  ) {}

  @Get('blocks')
  @ApiOperation({ operationId: 'listBlocks', summary: 'Users I blocked' })
  @ApiOkResponse({ type: BlockListDto })
  async listBlocks(@CurrentIdentity() identity: VerifiedIdentity): Promise<BlockListDto> {
    const user = await this.gate.requireActiveUser(identity);
    return this.blocks.list(user._id);
  }

  @Post('blocks')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'blockUser', summary: 'Block a user' })
  @ApiNoContentResponse({ description: 'Blocked (idempotent).' })
  async blockUser(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: BlockRequestDto,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.blocks.block(user._id, new Types.ObjectId(body.userId));
  }

  @Delete('blocks/:userId')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'unblockUser', summary: 'Unblock a user' })
  @ApiNoContentResponse({ description: 'Unblocked (idempotent).' })
  async unblockUser(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('userId') userId: string,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.blocks.unblock(user._id, parseObjectId(userId, 'userId'));
  }

  @Post('reports')
  @CheckRevoked()
  @ApiOperation({ operationId: 'reportUser', summary: 'Report a user (optionally in a group)' })
  @ApiCreatedResponse({ type: ReportCreatedDto })
  async reportUser(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: ReportRequestDto,
  ): Promise<ReportCreatedDto> {
    const user = await this.gate.requireActiveUser(identity);
    const report = await this.reports.file(user._id, {
      targetId: new Types.ObjectId(body.targetUserId),
      ...(body.groupId ? { groupId: new Types.ObjectId(body.groupId) } : {}),
      reason: body.reason,
      ...(body.details ? { details: body.details } : {}),
      alsoBlock: body.alsoBlock ?? false,
    });
    return { id: report._id.toHexString(), status: report.status };
  }
}
