import { Controller, Get, Query } from '@nestjs/common';
import { ApiOkResponse, ApiOperation, ApiPropertyOptional, ApiTags } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsInt, IsOptional, Max, Min } from 'class-validator';

import { CurrentIdentity } from '../auth/auth.decorators';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from '../users/onboarding-gate';
import { NearbyResponseDto } from './nearby.mapper';
import { NEARBY_LIMIT_DEFAULT, NEARBY_LIMIT_MAX, NearbyService } from './nearby.service';

/** Query parameters for `GET /v1/nearby`. */
export class NearbyQueryDto {
  @ApiPropertyOptional({ minimum: 1, maximum: NEARBY_LIMIT_MAX, default: NEARBY_LIMIT_DEFAULT })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(NEARBY_LIMIT_MAX)
  readonly limit?: number;
}

/** Nearby radar endpoint (`GET /v1/nearby`). */
@ApiTags('nearby')
@Controller('nearby')
export class NearbyController {
  constructor(
    private readonly nearby: NearbyService,
    private readonly gate: OnboardingGate,
  ) {}

  @Get()
  @ApiOperation({ operationId: 'listNearby', summary: 'People near my live intent' })
  @ApiOkResponse({ type: NearbyResponseDto })
  async listNearby(
    @CurrentIdentity() identity: VerifiedIdentity,
    @Query() query: NearbyQueryDto,
  ): Promise<NearbyResponseDto> {
    const user = await this.gate.requireOnboardedUser(identity);
    return this.nearby.listNearby(user, query.limit ?? NEARBY_LIMIT_DEFAULT);
  }
}
