import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsIn,
  IsInt,
  IsNotEmpty,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  ValidateIf,
  ValidateNested,
} from 'class-validator';

import {
  MAX_ITEM_QUANTITY,
  MAX_ITEMS_PER_MEMBER,
  MAX_SHARE_INR,
  PAYMENT_METHODS,
  type PaymentMethod,
} from '../group.schema';

function trimString({ value }: { readonly value: unknown }): unknown {
  return typeof value === 'string' ? value.trim() : value;
}

export class MeetingPointRequestDto {
  @ApiProperty({ minLength: 1, maxLength: 60, example: 'Main gate' })
  @Transform(trimString)
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  readonly label!: string;

  @ApiPropertyOptional({ maxLength: 120, example: 'Near the guard cabin' })
  @IsOptional()
  @Transform(trimString)
  @IsString()
  @MaxLength(120)
  readonly note?: string;
}

export class GroupItemInputDto {
  @ApiProperty({ minLength: 1, maxLength: 60, example: 'Lays Magic Masala' })
  @Transform(trimString)
  @IsString()
  @IsNotEmpty()
  @MaxLength(60)
  readonly name!: string;

  @ApiPropertyOptional({ minimum: 1, maximum: MAX_ITEM_QUANTITY, default: 1, example: 1 })
  @ValidateIf((_, value) => value !== undefined)
  @IsInt()
  @Min(1)
  @Max(MAX_ITEM_QUANTITY)
  readonly quantity: number = 1;

  @ApiPropertyOptional({
    type: Number,
    nullable: true,
    minimum: 0,
    maximum: MAX_SHARE_INR,
    example: 20,
  })
  @IsOptional()
  @IsInt()
  @Min(0)
  @Max(MAX_SHARE_INR)
  readonly amountInr?: number | null;
}

export class MyItemsRequestDto {
  @ApiProperty({ type: [GroupItemInputDto], maxItems: MAX_ITEMS_PER_MEMBER })
  @IsArray()
  @ArrayMaxSize(MAX_ITEMS_PER_MEMBER)
  @ValidateNested({ each: true })
  @Type(() => GroupItemInputDto)
  readonly items!: GroupItemInputDto[];

  @ApiPropertyOptional({ minimum: 0, maximum: MAX_SHARE_INR, example: 20 })
  @ValidateIf((_, value) => value !== undefined)
  @IsInt()
  @Min(0)
  @Max(MAX_SHARE_INR)
  readonly shareInr?: number;
}

export class PaymentMarkRequestDto {
  @ApiProperty({ enum: PAYMENT_METHODS, example: 'upi' })
  @IsIn(PAYMENT_METHODS)
  readonly method!: PaymentMethod;

  @ApiPropertyOptional({ enum: ['sent'], example: 'sent' })
  @IsOptional()
  @IsIn(['sent'])
  readonly status?: 'sent';
}
