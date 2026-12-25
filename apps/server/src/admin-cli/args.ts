import {
  REPORT_ACTIONS,
  REPORT_STATUSES,
  type ReportAction,
  type ReportStatus,
} from '../safety/report.schema';

export type AdminCommand =
  | { readonly kind: 'help' }
  | { readonly kind: 'reports'; readonly status: ReportStatus }
  | {
      readonly kind: 'resolve';
      readonly reportId: string;
      readonly status: Exclude<ReportStatus, 'open'>;
      readonly action: ReportAction;
      readonly note?: string;
    }
  | { readonly kind: 'suspend'; readonly userId: string; readonly reason: string }
  | { readonly kind: 'reinstate'; readonly userId: string }
  | { readonly kind: 'delete-user'; readonly email: string };

/** A mistake in the command line; the message is meant for the person typing. */
export class UsageError extends Error {}

const ID_PATTERN = /^[a-f0-9]{24}$/;

export const USAGE = `Nearbae admin tool. It works on the live server.

  reports [open|actioned|dismissed]             list reports, newest first (default: open)
  resolve <reportId> dismissed [note]           close a report without action
  resolve <reportId> actioned <action> [note]   close a report; action: warned, suspended or deleted
                                                (only a record: run suspend first to block the person)
  suspend <userId> <reason>                     block an account; the userId is the "About" of a report
                                                (the reason is not shown to the person)
  reinstate <userId>                            lift a suspension
  delete-user <email>                           for someone who asked by email to be deleted; cannot be
                                                undone, so it asks for the email again
`;

/** Turns the words after the program name into a command. Throws `UsageError`. */
export function parseArgs(argv: readonly string[]): AdminCommand {
  const [name, ...rest] = argv;
  switch (name) {
    case undefined:
    case 'help':
    case '--help':
      return { kind: 'help' };
    case 'reports':
      return { kind: 'reports', status: oneOf(REPORT_STATUSES, rest[0] ?? 'open', 'status') };
    case 'resolve':
      return parseResolve(rest);
    case 'suspend':
      return { kind: 'suspend', userId: id(rest[0], 'userId'), reason: text(rest, 1, 'reason') };
    case 'reinstate':
      return { kind: 'reinstate', userId: id(rest[0], 'userId') };
    case 'delete-user':
      return { kind: 'delete-user', email: text(rest, 0, 'email') };
    default:
      throw new UsageError(`Unknown command "${name}".`);
  }
}

function parseResolve(rest: readonly string[]): AdminCommand {
  const reportId = id(rest[0], 'reportId');
  const status = oneOf(['actioned', 'dismissed'] as const, rest[1], 'decision');
  const isUpheld = status === 'actioned';
  const action = isUpheld ? oneOf(REPORT_ACTIONS, rest[2], 'action') : 'none';
  if (isUpheld && action === 'none') {
    throw new UsageError('An upheld report needs an action: warned, suspended or deleted.');
  }
  const note = rest
    .slice(isUpheld ? 3 : 2)
    .join(' ')
    .trim();
  return { kind: 'resolve', reportId, status, action, ...(note === '' ? {} : { note }) };
}

function id(value: string | undefined, name: string): string {
  if (value === undefined || !ID_PATTERN.test(value)) {
    throw new UsageError(`${name} must be the 24-character id shown by "reports".`);
  }
  return value;
}

function text(rest: readonly string[], from: number, name: string): string {
  const value = rest.slice(from).join(' ').trim();
  if (value === '') throw new UsageError(`${name} is missing.`);
  return value;
}

function oneOf<T extends string>(
  allowed: readonly T[],
  value: string | undefined,
  name: string,
): T {
  const found = allowed.find((option) => option === value);
  if (found === undefined) {
    throw new UsageError(`${name} must be one of: ${allowed.join(', ')}.`);
  }
  return found;
}
