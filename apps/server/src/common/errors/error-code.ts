/**
 * Stable machine-readable error codes. Must mirror `components.schemas.ErrorCode` in
 * `docs/api/openapi.yaml` exactly (enforced by error-code.spec.ts).
 */
export const ERROR_CODES = [
  // auth & account
  'UNAUTHENTICATED',
  'APP_CHECK_FAILED',
  'ACCOUNT_SUSPENDED',
  'ACCOUNT_DELETED',
  'LEGAL_ACCEPTANCE_REQUIRED',
  'LEGAL_VERSION_OUTDATED',
  'AGE_CONFIRMATION_REQUIRED',
  'ONBOARDING_INCOMPLETE',
  'EMAIL_NOT_VERIFIED',
  'UPDATE_REQUIRED',
  // generic
  'VALIDATION_FAILED',
  'NOT_FOUND',
  'FORBIDDEN',
  'THROTTLED',
  'SERVICE_UNAVAILABLE',
  'INTERNAL_ERROR',
  // profile
  'INVALID_UPI_ID',
  // circles
  'CIRCLE_CODE_INVALID',
  'CIRCLE_ALREADY_MEMBER',
  'EMAIL_DOMAIN_NO_MATCH',
  'EMAIL_DOMAIN_NOT_ALLOWED',
  'INVITE_ATTEMPTS_LOCKED',
  'NOT_CIRCLE_MEMBER',
  'LAST_ADMIN',
  // intents & nearby
  'INTENT_ALREADY_ACTIVE',
  'INTENT_NOT_ACTIVE',
  'INTENT_REQUIRED',
  // requests
  'TARGET_NOT_AVAILABLE',
  'REQUEST_LIMIT_REACHED',
  'REQUEST_RATE_LIMITED',
  'REQUEST_ALREADY_PENDING',
  'REQUEST_EXPIRED',
  'REQUEST_NOT_PENDING',
  'BLOCKED',
  // groups
  'ALREADY_IN_GROUP',
  'GROUP_FULL',
  'NOT_HOST',
  'NOT_JOINER',
  'GROUP_NOT_OPEN',
  'GROUP_NOT_ORDERED',
  'HOST_CHANGE_LOCKED',
  'HOST_HAS_NO_UPI',
  'PAYMENT_STATE_INVALID',
  'PAYMENTS_NOT_SETTLED',
  'ITEM_UNAVAILABLE_UNRESOLVED',
  'NOT_ENOUGH_MEMBERS',
  'ALREADY_RECEIVED',
  'LEAVE_NOT_ALLOWED',
  'SHARE_REQUIRED',
  'ITEMS_MISSING',
  'REMIND_TOO_SOON',
  'RATE_LIMITED',
  'NOT_MEMBER',
  'GROUP_NOT_HOST_NEEDED',
  'RATING_NOT_ALLOWED',
  // runs
  'RUN_TIME_INVALID',
  'RUN_FULL',
  'RUN_ALREADY_JOINED',
  'RUN_NOT_SCHEDULED',
  'NOT_RUN_PARTICIPANT',
  'HOST_MUST_CANCEL',
  // safety & admin
  'CANNOT_BLOCK_SELF',
  'CANNOT_REPORT_SELF',
  'REPORT_ALREADY_OPEN',
  'USER_NOT_SUSPENDED',
] as const;

export type ErrorCode = (typeof ERROR_CODES)[number];

export type ErrorDetails = Readonly<Record<string, unknown>>;

/** The only error body shape the API ever returns (`ErrorEnvelope` in OpenAPI). */
export interface ErrorEnvelope {
  readonly error: {
    readonly code: ErrorCode;
    readonly message: string;
    readonly details: ErrorDetails;
  };
}
