import { Global, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { type App, cert, getApps, initializeApp } from 'firebase-admin/app';
import { getAppCheck } from 'firebase-admin/app-check';
import { getAuth } from 'firebase-admin/auth';

import type { EnvService } from '../config/env.config';
import { decodeServiceAccount } from '../config/env.validation';
import { FirebaseIdentityVerifier } from './firebase-identity-verifier';
import { IDENTITY_VERIFIER, type IdentityVerifier } from './identity-verifier';

const APP_NAME = 'nearbae-server';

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
  ],
  exports: [IDENTITY_VERIFIER],
})
export class FirebaseAdminModule {}
