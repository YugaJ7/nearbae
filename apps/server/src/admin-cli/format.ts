import type { AdminReportDto, AdminReportPageDto } from '../admin/admin-safety.dto';

/** The report queue as text for a terminal. */
export function formatReports(page: AdminReportPageDto): string {
  if (page.items.length === 0) return 'No reports.\n';
  const more = page.nextBefore === null ? '' : '\nOnly the newest 50 are shown.\n';
  return `${page.items.map(formatReport).join('\n')}${more}`;
}

function formatReport(report: AdminReportDto): string {
  const lines = [
    `Report ${report.id} · ${report.status} · ${report.createdAt}`,
    `  About    ${report.targetUserId} (${String(report.targetOpenReportCount)} open)`,
    `  From     ${report.reporterId}`,
    `  Reason   ${report.reason}`,
    ...(report.details === null ? [] : [`  Details  ${printable(report.details)}`]),
    ...(report.resolution === null ? [] : [`  Decision ${report.resolution.action}`]),
    ...(report.evidence?.messages ?? []).map((message) => {
      const who = message.senderId === report.targetUserId ? 'reported' : message.senderId;
      return `  Chat     ${message.createdAt} ${who}: ${printable(message.body)}`;
    }),
  ];
  return `${lines.join('\n')}\n`;
}

/** Text typed by users, without control characters that could rewrite the terminal. */
export function printable(text: string): string {
  return text.replace(/[\p{Cc}\p{Cf}\u2028\u2029]+/gu, ' ').trim();
}
