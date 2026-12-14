import { ApiProperty } from '@nestjs/swagger';
import { ArrayMaxSize, IsArray, IsString, Matches } from 'class-validator';

import { EMAIL_DOMAIN_PATTERN } from '../circles/verification/email-domain';

/** OpenAPI `AdminCircleUpdate`. */
export class AdminCircleUpdateDto {
  @ApiProperty({ type: [String], maxItems: 5 })
  @IsArray()
  @ArrayMaxSize(5)
  @IsString({ each: true })
  @Matches(EMAIL_DOMAIN_PATTERN, { each: true })
  readonly emailDomains!: string[];
}
