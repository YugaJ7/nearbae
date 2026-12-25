import type { INestApplication, Type } from '@nestjs/common';
import { Test } from '@nestjs/testing';

import { AppModule } from '../../src/app.module';
import { configureApp } from '../../src/common/http/configure-app';
import { FIREBASE_ACCOUNTS } from '../../src/firebase/firebase-accounts';
import { IDENTITY_VERIFIER } from '../../src/firebase/identity-verifier';
import { FakeIdentityVerifier } from './fake-identity-verifier';

/**
 * Boots the real AppModule (with the production HTTP setup) against the in-memory MongoDB, with
 * firebase-admin replaced by {@link FakeIdentityVerifier} (pass one in to mint tokens).
 */
export interface TestAppOptions {
  /** Extra test-only controllers mounted behind the real global guards. */
  readonly controllers?: readonly Type[];
}

export async function createTestApp(
  identity: FakeIdentityVerifier = new FakeIdentityVerifier(),
  options: TestAppOptions = {},
): Promise<INestApplication> {
  const moduleRef = await Test.createTestingModule({
    imports: [AppModule],
    controllers: [...(options.controllers ?? [])],
  })
    .overrideProvider(IDENTITY_VERIFIER)
    .useValue(identity)
    .overrideProvider(FIREBASE_ACCOUNTS)
    .useValue(identity)
    .compile();
  const app = moduleRef.createNestApplication({ logger: false });
  configureApp(app);
  await app.init();
  return app;
}
