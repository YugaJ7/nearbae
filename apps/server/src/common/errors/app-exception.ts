import { HttpException, type HttpStatus } from '@nestjs/common';

import type { ErrorCode, ErrorDetails } from './error-code';

/** Throw this from any layer to return a specific `ErrorCode` in the error envelope. */
export class AppException extends HttpException {
  constructor(
    readonly code: ErrorCode,
    message: string,
    status: HttpStatus,
    readonly details: ErrorDetails = {},
  ) {
    super(message, status);
    this.name = 'AppException';
  }
}
