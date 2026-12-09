import { ApiProperty } from '@nestjs/swagger';

import { MeDto, OnboardingFlagsDto } from '../users/me.dto';

/** OpenAPI `SessionResponse`. */
export class SessionResponseDto {
  @ApiProperty({ type: MeDto }) readonly user!: MeDto;

  @ApiProperty({ type: OnboardingFlagsDto }) readonly needsOnboarding!: OnboardingFlagsDto;

  @ApiProperty() readonly isNewUser!: boolean;

  @ApiProperty({
    type: [String],
    description: 'Circles joined by email domain; always empty until the circles module ships.',
  })
  readonly autoJoinedCircleIds!: readonly string[];
}
