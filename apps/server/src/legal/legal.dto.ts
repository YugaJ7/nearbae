import { ApiProperty } from '@nestjs/swagger';
import { IsBoolean, IsNotEmpty, IsString, MaxLength } from 'class-validator';

const VERSION_MAX_LENGTH = 20;

/** OpenAPI `LegalAcceptanceRequest`: body for `POST /v1/me/legal-acceptance`. */
export class LegalAcceptanceRequestDto {
  @ApiProperty({ example: '1.0', maxLength: VERSION_MAX_LENGTH })
  @IsString()
  @IsNotEmpty()
  @MaxLength(VERSION_MAX_LENGTH)
  readonly termsVersion!: string;

  @ApiProperty({ example: '1.0', maxLength: VERSION_MAX_LENGTH })
  @IsString()
  @IsNotEmpty()
  @MaxLength(VERSION_MAX_LENGTH)
  readonly privacyVersion!: string;

  @ApiProperty({ example: true })
  @IsBoolean()
  readonly ageConfirmed!: boolean;
}
