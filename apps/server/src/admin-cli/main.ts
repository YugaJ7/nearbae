import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { createInterface } from 'node:readline/promises';

import { callApi, toApiCall } from './admin-api';
import { type AdminCommand, parseArgs, USAGE, UsageError } from './args';
import { openSession, readAndroidApp } from './firebase-session';
import { formatReports, printable } from './format';

const DEFAULT_API_URL = 'https://nearbae-api.onrender.com';
const SERVER_DIR = resolve(__dirname, '../..');
const GOOGLE_SERVICES = resolve(SERVER_DIR, '../mobile/android/app/google-services.json');

function say(text: string): void {
  process.stdout.write(`${text}\n`);
}

/** A blank line in `.env` counts as absent, as on the server. */
function optional(name: string): string | undefined {
  const value = process.env[name]?.trim();
  return value === '' ? undefined : value;
}

function required(name: string): string {
  const value = optional(name);
  if (value === undefined) throw new Error(`${name} is missing in apps/server/.env.`);
  return value;
}

/** Tokens go to this address, so it must be encrypted unless it is this computer. */
function apiUrl(): string {
  const url = new URL(optional('ADMIN_API_URL') ?? DEFAULT_API_URL);
  if (url.protocol !== 'https:' && url.hostname !== 'localhost') {
    throw new Error('ADMIN_API_URL must start with https://.');
  }
  return url.origin;
}

async function isConfirmed(command: AdminCommand, baseUrl: string): Promise<boolean> {
  if (command.kind !== 'delete-user') return true;
  const prompt = createInterface({ input: process.stdin, output: process.stdout });
  try {
    const typed = await prompt.question(
      `This deletes the account of ${printable(command.email)} on ${baseUrl} for good. Type the email again: `,
    );
    return typed.trim().toLowerCase() === command.email.toLowerCase();
  } finally {
    prompt.close();
  }
}

async function run(argv: readonly string[]): Promise<void> {
  const command = parseArgs(argv);
  if (command.kind === 'help') {
    say(USAGE);
    return;
  }
  process.loadEnvFile(resolve(SERVER_DIR, '.env'));
  const android = readAndroidApp(await readFile(GOOGLE_SERVICES, 'utf8'));
  const adminUid = required('ADMIN_UIDS').split(',')[0]?.trim() ?? '';
  const baseUrl = apiUrl();
  if (!(await isConfirmed(command, baseUrl))) {
    throw new Error('The emails differ. Nothing was deleted.');
  }
  say(`Working on ${baseUrl}. The first answer can take a minute.`);
  const session = await openSession(
    android,
    required('FIREBASE_SERVICE_ACCOUNT_BASE64'),
    adminUid,
    optional('FIREBASE_WEB_API_KEY') ?? android.apiKey,
  );
  const page = await callApi(baseUrl, session, toApiCall(command));
  say(command.kind === 'reports' && page !== undefined ? formatReports(page) : 'Done.');
  if (command.kind === 'resolve' && ['suspended', 'deleted'].includes(command.action)) {
    say('This only records the decision. If the account still exists, also run: suspend <userId>');
  }
}

run(process.argv.slice(2)).catch((error: unknown) => {
  const message = error instanceof Error ? error.message : 'Unknown error';
  process.stderr.write(`${message}\n${error instanceof UsageError ? `\n${USAGE}` : ''}`);
  process.exitCode = 1;
});
