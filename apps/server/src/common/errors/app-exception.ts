import { HttpException, type HttpStatus } from '@nestjs/common';

/** HTTP 426 Upgrade Required, which Nest's `HttpStatus` enum does not list. */
export const UPGRADE_REQUIRED_STATUS = 426;

import type { ErrorCode, ErrorDetails } from './error-code';

/** Throw this from any layer to return a specific `ErrorCode` in the error envelope. */
export class AppException extends HttpException {
  constructor(
    readonly code: ErrorCode,
    message: string,
    status: HttpStatus | typeof UPGRADE_REQUIRED_STATUS,
    readonly details: ErrorDetails = {},
  ) {
    super(message, status);
    this.name = 'AppException';
  }
}
