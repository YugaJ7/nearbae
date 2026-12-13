import { HttpStatus } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';
import type { Gender } from '../users/user.constants';

/**
 * Ensures `womenOnlyRadar: true` is only enabled by users whose gender is `female`.
 * Throws 403 `WOMEN_ONLY_NOT_ALLOWED` otherwise.
 */
export function assertWomenOnlyRadarAllowed(
  gender: Gender | undefined,
  womenOnlyRadar: boolean,
): void {
  if (womenOnlyRadar && gender !== 'female') {
    throw new AppException(
      'WOMEN_ONLY_NOT_ALLOWED',
      'Women-only radar requires gender to be female',
      HttpStatus.FORBIDDEN,
    );
  }
}
