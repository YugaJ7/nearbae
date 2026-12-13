import {
  type ArgumentsHost,
  BadRequestException,
  HttpStatus,
  Logger,
  NotFoundException,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ThrottlerException } from '@nestjs/throttler';

import { AllExceptionsFilter } from './all-exceptions.filter';
import { AppException } from './app-exception';
import { validationExceptionFactory } from './validation-exception.factory';

interface CapturedResponse {
  statusCode?: number;
  body?: unknown;
  headers: Map<string, string | number>;
}

function createHost(captured: CapturedResponse, presetHeaders: Record<string, string> = {}) {
  for (const [key, value] of Object.entries(presetHeaders)) {
    captured.headers.set(key.toLowerCase(), value);
  }
  const response = {
    headersSent: false,
    status(code: number) {
      captured.statusCode = code;
      return this;
    },
    json(body: unknown) {
      captured.body = body;
      return this;
    },
    getHeader(name: string) {
      return captured.headers.get(name.toLowerCase());
    },
    setHeader(name: string, value: string | number) {
      captured.headers.set(name.toLowerCase(), value);
    },
  };
  return {
    switchToHttp: () => ({
      getResponse: () => response,
      getRequest: () => ({ method: 'GET', url: '/v1/x' }),
    }),
  } as unknown as ArgumentsHost;
}

function run(exception: unknown, presetHeaders?: Record<string, string>): CapturedResponse {
  const captured: CapturedResponse = { headers: new Map() };
  new AllExceptionsFilter().catch(exception, createHost(captured, presetHeaders));
  return captured;
}

describe('AllExceptionsFilter', () => {
  let errorSpy: jest.SpyInstance;

  beforeEach(() => {
    errorSpy = jest.spyOn(Logger.prototype, 'error').mockImplementation(() => undefined);
  });

  afterEach(() => {
    errorSpy.mockRestore();
  });

  it('renders an AppException as the envelope with its code and details', () => {
    const result = run(
      new AppException('GROUP_FULL', 'Group is full', HttpStatus.CONFLICT, { max: 4 }),
    );

    expect(result.statusCode).toBe(409);
    expect(result.body).toEqual({
      error: { code: 'GROUP_FULL', message: 'Group is full', details: { max: 4 } },
    });
  });

  it('maps validation errors to VALIDATION_FAILED with details.fields', () => {
    const exception = validationExceptionFactory([
      { property: 'amountInr', constraints: { max: 'amountInr must not be greater than 5000' } },
      {
        property: 'unknown',
        constraints: { whitelistValidation: 'property unknown should not exist' },
      },
    ]);

    const result = run(exception);

    expect(result.statusCode).toBe(400);
    expect(result.body).toEqual({
      error: {
        code: 'VALIDATION_FAILED',
        message: 'amountInr must not be greater than 5000',
        details: { fields: { amountInr: 'max', unknown: 'whitelistValidation' } },
      },
    });
  });

  it('flattens nested validation errors with dotted paths', () => {
    const exception = validationExceptionFactory([
      {
        property: 'location',
        children: [{ property: 'lat', constraints: { isLatitude: 'lat must be a latitude' } }],
      },
    ]);

    expect(run(exception).body).toMatchObject({
      error: { details: { fields: { 'location.lat': 'isLatitude' } } },
    });
  });

  it('maps a plain BadRequestException (e.g. malformed JSON) to VALIDATION_FAILED', () => {
    const result = run(new BadRequestException('Unexpected token'));
    expect(result.statusCode).toBe(400);
    expect(result.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });
  });

  it('maps ThrottlerException to 429 THROTTLED with retryAfterS from Retry-After', () => {
    const result = run(new ThrottlerException(), { 'Retry-After': '42' });

    expect(result.statusCode).toBe(429);
    expect(result.headers.get('retry-after')).toBe('42');
    expect(result.body).toEqual({
      error: { code: 'THROTTLED', message: 'Too many requests', details: { retryAfterS: 42 } },
    });
  });

  it('sets a Retry-After header when the throttler did not', () => {
    const result = run(new ThrottlerException());
    expect(result.headers.get('retry-after')).toBe('60');
    expect(result.body).toMatchObject({ error: { details: { retryAfterS: 60 } } });
  });

  it('maps NotFoundException to NOT_FOUND', () => {
    const result = run(new NotFoundException('Cannot GET /nope'));
    expect(result.statusCode).toBe(404);
    expect(result.body).toEqual({
      error: { code: 'NOT_FOUND', message: 'Cannot GET /nope', details: {} },
    });
  });

  it('maps ServiceUnavailableException to SERVICE_UNAVAILABLE', () => {
    const result = run(new ServiceUnavailableException());
    expect(result.statusCode).toBe(503);
    expect(result.body).toMatchObject({ error: { code: 'SERVICE_UNAVAILABLE' } });
  });

  it('maps an unknown error to 500 INTERNAL_ERROR without leaking the stack and logs it', () => {
    const error = new Error('db password is hunter2');
    const result = run(error);

    expect(result.statusCode).toBe(500);
    expect(result.body).toEqual({
      error: { code: 'INTERNAL_ERROR', message: 'Internal server error', details: {} },
    });
    expect(JSON.stringify(result.body)).not.toContain('hunter2');
    expect(errorSpy).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(errorSpy.mock.calls)).not.toContain('hunter2');
    expect(JSON.stringify(errorSpy.mock.calls)).toContain('Error');
  });

  it('handles non-Error throwables', () => {
    expect(run('boom').statusCode).toBe(500);
  });
});
