/**
 * Typed, fail-closed validation of the server environment (SPEC §6.2, ADR 0025 rule 1).
 * Error messages name the offending keys but never echo their values (they may be secrets).
 */

export const NODE_ENVS = ['development', 'test', 'production'] as const;
export type NodeEnv = (typeof NODE_ENVS)[number];

export const LOG_LEVELS = ['fatal', 'error', 'warn', 'info', 'debug', 'trace', 'silent'] as const;
export type LogLevel = (typeof LOG_LEVELS)[number];

export interface Env {
  readonly NODE_ENV: NodeEnv;
  readonly PORT: number;
  readonly LOG_LEVEL: LogLevel;
  readonly MONGODB_URI: string;
  readonly FIREBASE_PROJECT_ID: string;
  readonly FIREBASE_SERVICE_ACCOUNT_BASE64: string | undefined;
  readonly CORS_ORIGINS: readonly string[];
  readonly WEB_BASE_URL: string;
  readonly APP_CHECK_ENFORCE: boolean;
  readonly DEFAULT_FEE_SAVED_INR: number;
  readonly ENABLE_DEV_ROUTES: boolean;
  readonly ADMIN_UIDS: readonly string[];
  /** True when the `RENDER` env var is present (set by Render on every service). */
  readonly RENDER: boolean;
}

export class EnvValidationError extends Error {
  constructor(readonly problems: readonly string[]) {
    super(`Invalid server environment — refusing to boot:\n  - ${problems.join('\n  - ')}`);
    this.name = 'EnvValidationError';
  }
}

const DEFAULT_PORT = 3000;
const MAX_PORT = 65_535;
const DEFAULT_FEE_SAVED_INR = 30;
const LOCAL_NODE_ENVS: readonly NodeEnv[] = ['development', 'test'];

type Raw = Record<string, unknown>;

/** Reads a key as a trimmed string; non-strings and blank values count as absent. */
function readString(raw: Raw, key: string): string | undefined {
  const value = raw[key];
  if (typeof value !== 'string') {
    return undefined;
  }
  const trimmed = value.trim();
  return trimmed === '' ? undefined : trimmed;
}

function isOneOf<T extends string>(values: readonly T[], value: string): value is T {
  return (values as readonly string[]).includes(value);
}

function isHttpUrl(value: string): boolean {
  try {
    const url = new URL(value);
    return url.protocol === 'https:' || url.protocol === 'http:';
  } catch {
    return false;
  }
}

function parseCsv(value: string | undefined): string[] {
  if (value === undefined) {
    return [];
  }
  return value
    .split(',')
    .map((item) => item.trim())
    .filter((item) => item !== '');
}

class Reader {
  readonly problems: string[] = [];

  constructor(private readonly raw: Raw) {}

  enumOf<T extends string>(key: string, values: readonly T[], fallback: T): T {
    const value = readString(this.raw, key);
    if (value === undefined) {
      return fallback;
    }
    if (isOneOf(values, value)) {
      return value;
    }
    this.problems.push(`${key} must be one of: ${values.join(', ')}`);
    return fallback;
  }

  integer(key: string, fallback: number, min: number, max: number): number {
    const value = readString(this.raw, key);
    if (value === undefined) {
      return fallback;
    }
    const parsed = /^-?\d+$/.test(value) ? Number(value) : Number.NaN;
    if (!Number.isSafeInteger(parsed) || parsed < min || parsed > max) {
      this.problems.push(`${key} must be an integer between ${min} and ${max}`);
      return fallback;
    }
    return parsed;
  }

  boolean(key: string, fallback: boolean): boolean {
    const value = this.raw[key];
    if (value === undefined || value === '') {
      return fallback;
    }
    if (value === 'true') {
      return true;
    }
    if (value === 'false') {
      return false;
    }
    this.problems.push(`${key} must be "true" or "false"`);
    return fallback;
  }

  required(key: string, check: (value: string) => boolean, hint: string): string {
    const value = readString(this.raw, key);
    if (value === undefined) {
      this.problems.push(`${key} is required`);
      return '';
    }
    if (!check(value)) {
      this.problems.push(`${key} ${hint}`);
    }
    return value;
  }

  urlList(key: string): string[] {
    const items = parseCsv(readString(this.raw, key));
    if (!items.every(isHttpUrl)) {
      this.problems.push(`${key} must be a comma-separated list of http(s) origins`);
    }
    return items;
  }
}

/** ADR 0025 rule 1: unsafe switches are only allowed locally (development/test, not on Render). */
function failClosedProblems(env: Env): string[] {
  const isLocal = LOCAL_NODE_ENVS.includes(env.NODE_ENV) && !env.RENDER;
  if (isLocal) {
    return [];
  }
  const where = env.RENDER ? 'on Render' : `with NODE_ENV=${env.NODE_ENV}`;
  const problems: string[] = [];
  if (env.ENABLE_DEV_ROUTES) {
    problems.push(`ENABLE_DEV_ROUTES=true is not allowed ${where}`);
  }
  if (!env.APP_CHECK_ENFORCE) {
    problems.push(`APP_CHECK_ENFORCE=false is not allowed ${where}`);
  }
  return problems;
}

/** `validate` hook for `ConfigModule.forRoot`; throws {@link EnvValidationError} on any problem. */
export function validateEnv(raw: Raw): Env {
  const read = new Reader(raw);

  const env: Env = {
    // A missing NODE_ENV is treated as production so the unsafe switches stay locked.
    NODE_ENV: read.enumOf('NODE_ENV', NODE_ENVS, 'production'),
    PORT: read.integer('PORT', DEFAULT_PORT, 1, MAX_PORT),
    LOG_LEVEL: read.enumOf('LOG_LEVEL', LOG_LEVELS, 'info'),
    MONGODB_URI: read.required(
      'MONGODB_URI',
      (value) => value.startsWith('mongodb://') || value.startsWith('mongodb+srv://'),
      'must start with mongodb:// or mongodb+srv://',
    ),
    FIREBASE_PROJECT_ID: read.required(
      'FIREBASE_PROJECT_ID',
      (value) => /^[a-z0-9-]+$/.test(value),
      'must be a Firebase project id',
    ),
    FIREBASE_SERVICE_ACCOUNT_BASE64: readString(raw, 'FIREBASE_SERVICE_ACCOUNT_BASE64'),
    CORS_ORIGINS: read.urlList('CORS_ORIGINS'),
    WEB_BASE_URL: read
      .required('WEB_BASE_URL', isHttpUrl, 'must be an http(s) URL')
      .replace(/\/+$/, ''),
    APP_CHECK_ENFORCE: read.boolean('APP_CHECK_ENFORCE', true),
    DEFAULT_FEE_SAVED_INR: read.integer(
      'DEFAULT_FEE_SAVED_INR',
      DEFAULT_FEE_SAVED_INR,
      0,
      Number.MAX_SAFE_INTEGER,
    ),
    ENABLE_DEV_ROUTES: read.boolean('ENABLE_DEV_ROUTES', false),
    ADMIN_UIDS: parseCsv(readString(raw, 'ADMIN_UIDS')),
    RENDER: readString(raw, 'RENDER') !== undefined,
  };

  const problems = [...read.problems, ...failClosedProblems(env)];
  if (problems.length > 0) {
    throw new EnvValidationError(problems);
  }
  return env;
}
