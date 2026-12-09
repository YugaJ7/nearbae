import { HttpStatus } from '@nestjs/common';

import { AppException } from './app-exception';

/** Structural subset of class-validator's `ValidationError`. */
export interface ValidationErrorLike {
  readonly property: string;
  readonly constraints?: Readonly<Record<string, string>>;
  readonly children?: readonly ValidationErrorLike[];
}

interface FieldFailure {
  readonly path: string;
  readonly constraint: string;
  readonly message: string;
}

function flatten(errors: readonly ValidationErrorLike[], prefix = ''): FieldFailure[] {
  return errors.flatMap((error) => {
    const path = prefix === '' ? error.property : `${prefix}.${error.property}`;
    const own = Object.entries(error.constraints ?? {})
      .slice(0, 1)
      .map(([constraint, message]) => ({ path, constraint, message }));
    return [...own, ...flatten(error.children ?? [], path)];
  });
}

/**
 * `exceptionFactory` for the global ValidationPipe: produces `VALIDATION_FAILED` with
 * `details.fields` = `{ "<dotted.path>": "<first failed constraint>" }` (OpenAPI ValidationError).
 */
export function validationExceptionFactory(errors: readonly ValidationErrorLike[]): AppException {
  const failures = flatten(errors);
  const fields = Object.fromEntries(failures.map((failure) => [failure.path, failure.constraint]));
  const message = failures[0]?.message ?? 'Validation failed';
  return new AppException('VALIDATION_FAILED', message, HttpStatus.BAD_REQUEST, { fields });
}
