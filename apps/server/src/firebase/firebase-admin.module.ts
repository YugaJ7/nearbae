import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { type App, cert, getApps, initializeApp } from 'firebase-admin/app';
import { getAppCheck } from 'firebase-admin/app-check';
import { getAuth } from 'firebase-admin/auth';
import { getMessaging, type Messaging } from 'firebase-admin/messaging';

import type { EnvService } from '../config/env.config';
import { decodeServiceAccount } from '../config/env.validation';
import {
  FIREBASE_ACCOUNTS,
  type FirebaseAccounts,
  FirebaseAdminAccounts,
} from './firebase-accounts';
import { FirebaseIdentityVerifier } from './firebase-identity-verifier';
import { IDENTITY_VERIFIER, type IdentityVerifier } from './identity-verifier';

const APP_NAME = 'nearbae-server';

/** Injection token for the firebase-admin `Messaging` client (FCM HTTP v1, ADR 0032). Tests override it. */
export const FIREBASE_MESSAGING = Symbol('FIREBASE_MESSAGING');

/** One named firebase-admin app per process; the credential comes from the validated env. */
function firebaseApp(projectId: string, serviceAccountBase64: string | undefined): App {
  const existing = getApps().find((app) => app.name === APP_NAME);
  if (existing !== undefined) {
    return existing;
  }
  // env.validation guarantees a valid key outside NODE_ENV=test; tests inject a fake verifier.
  const account =
    serviceAccountBase64 === undefined ? undefined : decodeServiceAccount(serviceAccountBase64);
  return initializeApp(
    { projectId, ...(account === undefined ? {} : { credential: cert(account) }) },
    APP_NAME,
  );
}

@Global()
@Module({
  providers: [
    {
      provide: IDENTITY_VERIFIER,
      inject: [ConfigService],
      useFactory: (config: EnvService): IdentityVerifier => {
        const app = firebaseApp(
          config.get('FIREBASE_PROJECT_ID', { infer: true }),
          config.get('FIREBASE_SERVICE_ACCOUNT_BASE64', { infer: true }),
        );
        return new FirebaseIdentityVerifier(getAuth(app), getAppCheck(app));
      },
    },
    {
      provide: FIREBASE_ACCOUNTS,
      inject: [ConfigService],
      useFactory: (config: EnvService): FirebaseAccounts =>
        new FirebaseAdminAccounts(
          getAuth(
            firebaseApp(
              config.get('FIREBASE_PROJECT_ID', { infer: true }),
              config.get('FIREBASE_SERVICE_ACCOUNT_BASE64', { infer: true }),
            ),
          ),
        ),
    },
    {
      provide: FIREBASE_MESSAGING,
      inject: [ConfigService],
      useFactory: (config: EnvService): Messaging =>
        getMessaging(
          firebaseApp(
            config.get('FIREBASE_PROJECT_ID', { infer: true }),
            config.get('FIREBASE_SERVICE_ACCOUNT_BASE64', { infer: true }),
          ),
        ),
    },
  ],
  exports: [IDENTITY_VERIFIER, FIREBASE_ACCOUNTS, FIREBASE_MESSAGING],
})
export class FirebaseAdminModule {}
