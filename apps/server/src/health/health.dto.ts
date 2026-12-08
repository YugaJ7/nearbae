import { ApiProperty } from '@nestjs/swagger';

export const HEALTH_STATUSES = ['ok'] as const;
export type HealthStatus = (typeof HEALTH_STATUSES)[number];

export const DB_STATUSES = ['up', 'down'] as const;
export type DbStatus = (typeof DB_STATUSES)[number];

/** OpenAPI `Health`. */
export class HealthDto {
  @ApiProperty({ enum: HEALTH_STATUSES, enumName: 'HealthStatus' })
  readonly status!: HealthStatus;

  @ApiProperty({ example: '0.1.0' })
  readonly version!: string;

  @ApiProperty({ type: 'integer', minimum: 0 })
  readonly uptimeS!: number;

  @ApiProperty({
    enum: DB_STATUSES,
    enumName: 'DbStatus',
    description: 'Mongoose connection state (`readyState === 1` → `up`); no query is run.',
  })
  readonly db!: DbStatus;
}
