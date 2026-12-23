import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, Post } from '@nestjs/common';
import { ApiNoContentResponse, ApiOkResponse, ApiOperation, ApiTags } from '@nestjs/swagger';
import { Types } from 'mongoose';

import { CheckRevoked, CurrentIdentity } from '../auth/auth.decorators';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import { OBJECT_ID_PATTERN, RatingPromptListDto, RatingsRequestDto } from './ratings.dto';
import { RatingsService } from './ratings.service';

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

/** REST endpoints for post-order rating prompts (`/v1/me/rating-prompts`). */
@ApiTags('me')
@Controller('me/rating-prompts')
export class RatingsController {
  constructor(
    private readonly ratingsService: RatingsService,
    private readonly gate: OnboardingGate,
  ) {}

  @Get()
  @ApiOperation({ operationId: 'listRatingPrompts', summary: 'Open rating prompts' })
  @ApiOkResponse({ type: RatingPromptListDto })
  async listRatingPrompts(
    @CurrentIdentity() identity: VerifiedIdentity,
  ): Promise<RatingPromptListDto> {
    const user = await this.gate.requireActiveUser(identity);
    return this.ratingsService.listPrompts(user);
  }

  @Post(':promptId')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'submitRatings',
    summary: 'Submit ratings for an open rating prompt',
  })
  @ApiNoContentResponse({ description: 'Ratings stored and prompt deleted.' })
  async submitRatings(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('promptId') promptId: string,
    @Body() body: RatingsRequestDto,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.ratingsService.submit(user, parseObjectId(promptId, 'promptId'), body.ratings);
  }

  @Delete(':promptId')
  @CheckRevoked()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({
    operationId: 'skipRatings',
    summary: 'Skip and dismiss an open rating prompt',
  })
  @ApiNoContentResponse({ description: 'Prompt deleted.' })
  async skipRatings(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Param('promptId') promptId: string,
  ): Promise<void> {
    const user = await this.gate.requireActiveUser(identity);
    await this.ratingsService.skip(user, parseObjectId(promptId, 'promptId'));
  }
}
