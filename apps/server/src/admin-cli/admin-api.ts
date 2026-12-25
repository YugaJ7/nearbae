import type { AdminReportPageDto } from '../admin/admin-safety.dto';
import type { AdminCommand } from './args';

/** Short-lived tokens for one run of the tool. */
export interface AdminSession {
  readonly idToken: string;
  readonly appCheckToken: string;
}

interface ApiCall {
  readonly method: 'GET' | 'POST' | 'PATCH';
  readonly path: string;
  readonly body?: object;
}

/** The free server sleeps when idle and needs about a minute to wake. */
const TIMEOUT_MS = 90_000;

/** The API request behind a command. */
export function toApiCall(command: Exclude<AdminCommand, { kind: 'help' }>): ApiCall {
  switch (command.kind) {
    case 'reports':
      return { method: 'GET', path: `/v1/admin/reports?status=${command.status}&limit=50` };
    case 'resolve': {
      const { reportId, status, action, note } = command;
      return {
        method: 'PATCH',
        path: `/v1/admin/reports/${reportId}`,
        body: { status, action, ...(note === undefined ? {} : { note }) },
      };
    }
    case 'suspend':
      return {
        method: 'POST',
        path: `/v1/admin/users/${command.userId}/suspend`,
        body: { reason: command.reason },
      };
    case 'reinstate':
      return { method: 'POST', path: `/v1/admin/users/${command.userId}/reinstate` };
    case 'delete-user':
      return { method: 'POST', path: '/v1/admin/users/delete', body: { email: command.email } };
  }
}

/** Calls the live API like the app does, so every server rule and socket event still applies. */
export async function callApi(
  baseUrl: string,
  session: AdminSession,
  call: ApiCall,
  fetchFn: typeof fetch = fetch,
): Promise<AdminReportPageDto | undefined> {
  const response = await fetchFn(new URL(call.path, baseUrl), {
    method: call.method,
    headers: {
      Authorization: `Bearer ${session.idToken}`,
      'X-Firebase-AppCheck': session.appCheckToken,
      ...(call.body === undefined ? {} : { 'Content-Type': 'application/json' }),
    },
    ...(call.body === undefined ? {} : { body: JSON.stringify(call.body) }),
    // A redirect must not carry the tokens to another host.
    redirect: 'error',
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (!response.ok) throw new Error(await explain(response));
  if (response.status === 204) return undefined;
  return (await response.json()) as AdminReportPageDto;
}

async function explain(response: Response): Promise<string> {
  const body: unknown = await response.json().catch(() => undefined);
  const code = errorCode(body);
  const hint = code === 'FORBIDDEN' ? ' Is your UID in ADMIN_UIDS on Render?' : '';
  return `The server refused: ${String(response.status)} ${code}.${hint}`;
}

function errorCode(body: unknown): string {
  if (typeof body !== 'object' || body === null || !('error' in body)) return 'unknown error';
  const { error } = body;
  if (typeof error !== 'object' || error === null || !('code' in error)) return 'unknown error';
  return typeof error.code === 'string' ? error.code : 'unknown error';
}
