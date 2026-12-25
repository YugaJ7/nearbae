const DAY_MS = 24 * 60 * 60_000;

/** Reports and blocks are kept for up to a year (privacy policy, data-model §2.10, §2.11). */
export const SAFETY_RETENTION_MS = 365 * DAY_MS;
/** Chat evidence is dropped this long after a report is resolved. */
export const EVIDENCE_RETENTION_MS = 30 * DAY_MS;
/** A report counts towards auto-hide only if the two people met this recently (ADR 0025). */
export const QUALIFYING_WINDOW_MS = 30 * DAY_MS;
/** Qualifying open reports, each from a different person, that hide someone from nearby. */
export const AUTO_HIDE_REPORTS = 3;

export const EVIDENCE_MAX_MESSAGES = 50;
export const REPORT_DETAILS_MAX_LENGTH = 1000;
export const ADMIN_NOTE_MAX_LENGTH = 500;
export const SUSPEND_REASON_MIN_LENGTH = 3;
export const SUSPEND_REASON_MAX_LENGTH = 500;
