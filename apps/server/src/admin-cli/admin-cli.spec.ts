import type { AdminReportDto } from '../admin/admin-safety.dto';
import { callApi, toApiCall } from './admin-api';
import { parseArgs, UsageError } from './args';
import { readAndroidApp } from './firebase-session';
import { formatReports, printable } from './format';

const ID = 'a'.repeat(24);
const SESSION = { idToken: 'id-token', appCheckToken: 'app-check-token' };

function report(extra: Partial<AdminReportDto> = {}): AdminReportDto {
  return {
    id: ID,
    reporterId: 'b'.repeat(24),
    targetUserId: 'c'.repeat(24),
    groupId: null,
    reason: 'no_show',
    details: null,
    evidence: null,
    targetOpenReportCount: 2,
    status: 'open',
    resolution: null,
    createdAt: '2026-12-25T10:00:00.000Z',
    ...extra,
  };
}

describe('admin command line', () => {
  describe('parseArgs', () => {
    it('lists open reports by default', () => {
      expect(parseArgs(['reports'])).toEqual({ kind: 'reports', status: 'open' });
      expect(parseArgs(['reports', 'dismissed'])).toEqual({ kind: 'reports', status: 'dismissed' });
    });

    it('reads a decision with and without a note', () => {
      expect(parseArgs(['resolve', ID, 'dismissed', 'not', 'enough'])).toEqual({
        kind: 'resolve',
        reportId: ID,
        status: 'dismissed',
        action: 'none',
        note: 'not enough',
      });
      expect(parseArgs(['resolve', ID, 'actioned', 'warned'])).toEqual({
        kind: 'resolve',
        reportId: ID,
        status: 'actioned',
        action: 'warned',
      });
    });

    it.each([
      [['oops']],
      [['reports', 'closed']],
      [['resolve', 'not-an-id', 'dismissed']],
      [['resolve', ID, 'actioned']],
      [['resolve', ID, 'actioned', 'none']],
      [['suspend', ID]],
      [['reinstate']],
      [['delete-user']],
    ])('refuses %j', (argv) => {
      expect(() => parseArgs(argv)).toThrow(UsageError);
    });

    it('shows the help without a command', () => {
      expect(parseArgs([])).toEqual({ kind: 'help' });
    });
  });

  describe('callApi', () => {
    it('sends both tokens and the body to the matching endpoint', async () => {
      const fetchFn = jest
        .fn<Promise<Response>, [URL, RequestInit]>()
        .mockResolvedValue(new Response(null, { status: 204 }));

      const call = toApiCall({ kind: 'suspend', userId: ID, reason: 'Fraud' });
      await callApi('https://api.example.com', SESSION, call, fetchFn as unknown as typeof fetch);

      const [url, init] = fetchFn.mock.calls[0] ?? [];
      expect(url?.href).toBe(`https://api.example.com/v1/admin/users/${ID}/suspend`);
      expect(init).toMatchObject({
        method: 'POST',
        redirect: 'error',
        body: '{"reason":"Fraud"}',
        headers: { Authorization: 'Bearer id-token', 'X-Firebase-AppCheck': 'app-check-token' },
      });
    });

    it.each([
      [{ error: { code: 'NOT_FOUND' } }, 404, 'The server refused: 404 NOT_FOUND.'],
      [{ error: { code: 'FORBIDDEN' } }, 403, 'ADMIN_UIDS on Render'],
      ['oops', 502, 'The server refused: 502 unknown error.'],
    ])('explains the answer %j', async (body, status, message) => {
      const fetchFn = jest.fn().mockResolvedValue(new Response(JSON.stringify(body), { status }));
      const call = toApiCall({ kind: 'reports', status: 'open' });
      await expect(callApi('https://api.example.com', SESSION, call, fetchFn)).rejects.toThrow(
        message,
      );
    });
  });

  describe('output', () => {
    it('shows the reported person and the chat', () => {
      const text = formatReports({
        items: [
          report({
            details: 'Never came',
            evidence: {
              messages: [
                {
                  senderId: 'c'.repeat(24),
                  body: 'on my way',
                  createdAt: '2026-12-25T09:00:00.000Z',
                },
              ],
            },
          }),
        ],
        nextBefore: null,
      });
      expect(text).toContain(`About    ${'c'.repeat(24)} (2 open)`);
      expect(text).toContain('Never came');
      expect(text).toContain('reported: on my way');
    });

    it('says when there is nothing to do', () => {
      expect(formatReports({ items: [], nextBefore: null })).toBe('No reports.\n');
    });

    it('removes control characters users could send to a terminal', () => {
      expect(printable('hi\u001b[2J\nthere\u202e')).toBe('hi [2J there');
    });
  });

  it('finds the Android app in google-services.json', () => {
    const json = JSON.stringify({
      project_info: { project_id: 'demo' },
      client: [
        {
          client_info: {
            mobilesdk_app_id: '1:1:android:1',
            android_client_info: { package_name: 'com.nearbae.app' },
          },
          api_key: [{ current_key: 'demo-key' }],
        },
      ],
    });
    expect(readAndroidApp(json)).toEqual({
      projectId: 'demo',
      appId: '1:1:android:1',
      apiKey: 'demo-key',
    });
    expect(() => readAndroidApp('{}')).toThrow('com.nearbae.app');
  });
});
