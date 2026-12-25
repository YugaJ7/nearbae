import { type App, cert, initializeApp } from 'firebase-admin/app';
import { getAppCheck } from 'firebase-admin/app-check';
import { getAuth } from 'firebase-admin/auth';

import { decodeServiceAccount } from '../config/env.validation';
import type { AdminSession } from './admin-api';

const PACKAGE_NAME = 'com.nearbae.app';
const SIGN_IN_URL = 'https://identitytoolkit.googleapis.com/v1/accounts:signInWithCustomToken';
const TIMEOUT_MS = 30_000;

export interface AndroidApp {
  readonly projectId: string;
  readonly appId: string;
  readonly apiKey: string;
}

/** The parts of `google-services.json` the tool needs. Throws when the app is not in it. */
export function readAndroidApp(json: string): AndroidApp {
  const config = JSON.parse(json) as {
    project_info?: { project_id?: string };
    client?: {
      client_info?: {
        mobilesdk_app_id?: string;
        android_client_info?: { package_name?: string };
      };
      api_key?: { current_key?: string }[];
    }[];
  };
  const client = config.client?.find(
    (entry) => entry.client_info?.android_client_info?.package_name === PACKAGE_NAME,
  );
  const projectId = config.project_info?.project_id;
  const appId = client?.client_info?.mobilesdk_app_id;
  const apiKey = client?.api_key?.[0]?.current_key;
  if (projectId === undefined || appId === undefined || apiKey === undefined) {
    throw new Error(`google-services.json has no complete entry for ${PACKAGE_NAME}.`);
  }
  return { projectId, appId, apiKey };
}

/**
 * Signs the admin in for one run. The `admin` claim lives only in this one-hour token, so nobody's
 * account carries it permanently; the server also requires the UID in `ADMIN_UIDS` (ADR 0025 #3).
 */
export async function openSession(
  android: AndroidApp,
  serviceAccountBase64: string,
  adminUid: string,
  apiKey: string,
): Promise<AdminSession> {
  const account = decodeServiceAccount(serviceAccountBase64);
  if (account === undefined) {
    throw new Error('FIREBASE_SERVICE_ACCOUNT_BASE64 is not a base64-encoded service account.');
  }
  const app = initializeApp(
    { projectId: android.projectId, credential: cert(account) },
    'nearbae-admin-cli',
  );
  const [idToken, appCheck] = await Promise.all([
    signIn(app, adminUid, apiKey),
    getAppCheck(app).createToken(android.appId, { ttlMillis: 30 * 60_000 }),
  ]);
  return { idToken, appCheckToken: appCheck.token };
}

async function signIn(app: App, uid: string, apiKey: string): Promise<string> {
  // Fails here for a mistyped UID instead of silently creating a new Firebase user.
  await getAuth(app).getUser(uid);
  const token = await getAuth(app).createCustomToken(uid, { admin: true });
  const response = await fetch(`${SIGN_IN_URL}?key=${encodeURIComponent(apiKey)}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ token, returnSecureToken: true }),
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  const body = (await response.json()) as { idToken?: string };
  if (!response.ok || body.idToken === undefined) {
    throw new Error(
      `Firebase sign-in failed (${String(response.status)}). If the API key only allows the Android app, ` +
        'put the project "Web API key" in FIREBASE_WEB_API_KEY in apps/server/.env.',
    );
  }
  return body.idToken;
}
