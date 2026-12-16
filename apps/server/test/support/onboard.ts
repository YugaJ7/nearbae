import request from 'supertest';
import type { App } from 'supertest/types';

import { FAKE_APP_CHECK_TOKEN } from './fake-identity-verifier';

/**
 * Completes onboarding for an e2e user through the public API (accept current legal versions,
 * set name + gender), so routes behind the onboarding gate accept the token.
 */
export async function onboard(server: App, token: string, name = 'Test User'): Promise<void> {
  const current = (await request(server).get('/v1/legal/current').expect(200)).body as {
    termsVersion: string;
    privacyVersion: string;
  };
  await request(server)
    .post('/v1/me/legal-acceptance')
    .set('Authorization', `Bearer ${token}`)
    .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
    .send({
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
      ageConfirmed: true,
    })
    .expect((res) => {
      if (res.status >= 300) throw new Error(`legal acceptance failed: ${res.status}`);
    });
  await request(server)
    .patch('/v1/me')
    .set('Authorization', `Bearer ${token}`)
    .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
    .send({ name, gender: 'prefer_not' })
    .expect(200);
}
