import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  Post,
  Query,
} from '@nestjs/common';
import {
  ApiCreatedResponse,
  ApiNoContentResponse,
  ApiOkResponse,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { UsersService } from '../users/users.service';
import {
  CircleCreateRequestDto,
  CircleDetailDto,
  CircleDetailListResponseDto,
  CircleDto,
  CircleListResponseDto,
  InviteLinkDto,
  JoinByEmailResponseDto,
  JoinCircleRequestDto,
  SearchCirclesQueryDto,
} from './circles.dto';
import { CirclesService } from './circles.service';

/** Endpoints for circle search, creation, membership verification, leaving and invite links. */
@ApiTags('circles')
@Controller()
export class CirclesController {
  constructor(
    private readonly circles: CirclesService,
    private readonly users: UsersService,
  ) {}

  @Get('circles')
  @ApiOperation({ operationId: 'searchCircles', summary: 'Search circles' })
  @ApiOkResponse({ type: CircleListResponseDto })
  async searchCircles(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Query() query: SearchCirclesQueryDto,
  ): Promise<CircleListResponseDto> {
    const user = await this.users.requireActiveUser(identity);
    return this.circles.search(user, query);
  }

  @Post('circles')
  @CheckRevoked()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ operationId: 'createCircle', summary: 'Request a new circle' })
  @ApiCreatedResponse({ type: CircleDetailDto })
  async createCircle(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Body() body: CircleCreateRequestDto,
  ): Promise<CircleDetailDto> {
    const user = await this.users.requireActiveUser(identity);
    return this.circles.create(user, body);
  }

  @Get('circles/mine')
  @ApiOperation({ operationId: 'listMyCircles', summary: 'My verified circles' })
  @ApiOkResponse({ type: CircleDetailListResponseDto })
  async listMyCircles(
    @CurrentIdentity() identity: VerifiedIdentity,
  ): Promise<CircleDetailListResponseDto> {
    const user = await this.users.requireActiveUser(identity);
    return this.circles.listMine(user);
  }

  @Post('circles/join-by-email')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'joinCirclesByEmail',
    summary: 'Auto-join circles matching my verified email domain',
  })
  @ApiOkResponse({ type: JoinByEmailResponseDto })
  async joinCirclesByEmail(
    @CurrentIdentity() identity: VerifiedIdentity,
  ): Promise<JoinByEmailResponseDto> {
    const user = await this.users.requireActiveUser(identity);
    const joined = await this.circles.joinByEmail(user, identity);
    return { joined };
  }

  @Get('circle-invites/:code')
  @ApiOperation({
    operationId: 'previewInvite',
    summary: 'Preview a circle from an invite code',
  })
  @ApiOkResponse({ type: CircleDto })
  async previewInvite(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('code') code: string,
  ): Promise<CircleDto> {
    const user = await this.users.requireActiveUser(identity);
    return this.circles.previewInvite(user, code);
  }

  @Post('circles/:circleId/join')
  @CheckRevoked()
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    operationId: 'joinCircle',
    summary: 'Join a circle with its invite code',
  })
  @ApiOkResponse({ type: CircleDetailDto })
  async joinCircle(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('circleId') circleId: string,
    @Body() body: JoinCircleRequestDto,
  ): Promise<CircleDetailDto> {
    const user = await this.users.requireActiveUser(identity);
    return this.circles.join(user, circleId, body.code);
  }

  @Delete('circles/:circleId/membership')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ operationId: 'leaveCircle', summary: 'Leave a circle' })
  @ApiNoContentResponse()
  async leaveCircle(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('circleId') circleId: string,
  ): Promise<void> {
    const user = await this.users.requireActiveUser(identity);
    await this.circles.leave(user, circleId);
  }

  @Get('circles/:circleId/invite-link')
  @ApiOperation({ operationId: 'getInviteLink', summary: 'Shareable invite link' })
  @ApiOkResponse({ type: InviteLinkDto })
  async getInviteLink(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('circleId') circleId: string,
  ): Promise<InviteLinkDto> {
    const user = await this.users.requireActiveUser(identity);
    return this.circles.getInviteLink(user, circleId);
  }
}
