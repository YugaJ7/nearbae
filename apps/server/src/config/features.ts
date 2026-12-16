import type { Type } from '@nestjs/common';

import { AdminModule } from '../admin/admin.module';
import { CirclesModule } from '../circles/circles.module';
import { DevModule } from '../dev/dev.module';

/**
 * Modules gated behind `CIRCLES_ENABLED` (ADR 0031 #1: circles are out of v1).
 * Kept compiled and tested for v2, but unmounted unless `CIRCLES_ENABLED=true`.
 */
export function featureModules(circlesEnabled: boolean): Type[] {
  return circlesEnabled ? [CirclesModule, AdminModule] : [];
}

/**
 * Modules gated behind `ENABLE_DEV_ROUTES` (ADR 0025 #1, ADR 0031 #11).
 * Unmounted unless `ENABLE_DEV_ROUTES=true` (and env validation refuses `true` outside dev/test).
 */
export function devModules(enabled: boolean): Type[] {
  return enabled ? [DevModule] : [];
}
