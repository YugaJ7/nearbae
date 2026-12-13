import {
  type ArgumentsHost,
  Catch,
  type ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { ThrottlerException } from '@nestjs/throttler';

import { AppException } from './app-exception';
import type { ErrorCode, ErrorDetails, ErrorEnvelope } from './error-code';

const RETRY_AFTER_HEADER = 'Retry-After';
const DEFAULT_RETRY_AFTER_S = 60;

/** Minimal response surface used here (Express `Response` satisfies it). */
interface HttpResponseLike {
  readonly headersSent: boolean;
  status(code: number): this;
  json(body: unknown): this;
  getHeader(name: string): unknown;
  setHeader(name: string, value: string | number): void;
}

interface Rendered {
  readonly status: number;
  readonly code: ErrorCode;
  readonly message: string;
  readonly details: ErrorDetails;
}

const STATUS_CODES: Readonly<Partial<Record<number, ErrorCode>>> = {
  [HttpStatus.BAD_REQUEST]: 'VALIDATION_FAILED',
  [HttpStatus.UNAUTHORIZED]: 'UNAUTHENTICATED',
  [HttpStatus.FORBIDDEN]: 'FORBIDDEN',
  [HttpStatus.NOT_FOUND]: 'NOT_FOUND',
  [HttpStatus.METHOD_NOT_ALLOWED]: 'NOT_FOUND',
  [HttpStatus.PAYLOAD_TOO_LARGE]: 'VALIDATION_FAILED',
  [HttpStatus.UNSUPPORTED_MEDIA_TYPE]: 'VALIDATION_FAILED',
  [HttpStatus.UNPROCESSABLE_ENTITY]: 'VALIDATION_FAILED',
  [HttpStatus.TOO_MANY_REQUESTS]: 'THROTTLED',
  [HttpStatus.SERVICE_UNAVAILABLE]: 'SERVICE_UNAVAILABLE',
};

function messageOf(exception: HttpException): string {
  const response = exception.getResponse();
  if (typeof response === 'string') {
    return response;
  }
  const message = (response as { message?: unknown }).message;
  if (typeof message === 'string') {
    return message;
  }
  if (Array.isArray(message) && typeof message[0] === 'string') {
    return message[0];
  }
  return exception.message;
}

function retryAfterSeconds(response: HttpResponseLike): number {
  const parsed = Number(response.getHeader(RETRY_AFTER_HEADER));
  return Number.isFinite(parsed) && parsed > 0 ? Math.ceil(parsed) : DEFAULT_RETRY_AFTER_S;
}

/**
 * Renders every error as `{ error: { code, message, details } }` (SPEC §6.2). Unknown errors become
 * 500 `INTERNAL_ERROR` with a generic message; the full error is logged, never returned.
 */
@Catch()
export class AllExceptionsFilter implements ExceptionFilter {
  private readonly logger = new Logger(AllExceptionsFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const response = host.switchToHttp().getResponse<HttpResponseLike>();
    const rendered = this.render(exception, response);

    if (response.headersSent) {
      return;
    }
    const body: ErrorEnvelope = {
      error: { code: rendered.code, message: rendered.message, details: rendered.details },
    };
    response.status(rendered.status).json(body);
  }

  private render(exception: unknown, response: HttpResponseLike): Rendered {
    if (exception instanceof AppException) {
      return {
        status: exception.getStatus(),
        code: exception.code,
        message: exception.message,
        details: exception.details,
      };
    }
    if (exception instanceof ThrottlerException) {
      const retryAfterS = retryAfterSeconds(response);
      response.setHeader(RETRY_AFTER_HEADER, String(retryAfterS));
      return {
        status: HttpStatus.TOO_MANY_REQUESTS,
        code: 'THROTTLED',
        message: 'Too many requests',
        details: { retryAfterS },
      };
    }
    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      const code = STATUS_CODES[status];
      if (code !== undefined) {
        return { status, code, message: messageOf(exception), details: {} };
      }
    }
    this.logger.error(describeUnknown(exception));
    return {
      status: HttpStatus.INTERNAL_SERVER_ERROR,
      code: 'INTERNAL_ERROR',
      message: 'Internal server error',
      details: {},
    };
  }
}

/**
 * Error name plus stack frames, never the message: driver messages can carry
 * document values (e.g. an E11000 duplicate-key email), and logs hold no PII.
 */
function describeUnknown(exception: unknown): string {
  if (!(exception instanceof Error)) {
    return `Non-Error thrown (${typeof exception})`;
  }
  const frames = (exception.stack ?? '').split('\n').slice(1).join('\n');
  return frames.length > 0 ? `${exception.name}\n${frames}` : exception.name;
}
