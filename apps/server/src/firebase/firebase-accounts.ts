import type { Auth } from 'firebase-admin/auth';

/** Port for the Firebase account change behind deletion (ADR 0036). */
export interface FirebaseAccounts {
  /** Deletes the sign-in account. Resolves when it is already gone. */
  deleteUser(uid: string): Promise<void>;
}

export const FIREBASE_ACCOUNTS = Symbol('FIREBASE_ACCOUNTS');

const USER_NOT_FOUND = 'auth/user-not-found';

/** `FirebaseAccounts` backed by firebase-admin. */
export class FirebaseAdminAccounts implements FirebaseAccounts {
  constructor(private readonly auth: Pick<Auth, 'deleteUser'>) {}

  async deleteUser(uid: string): Promise<void> {
    await ignoreMissing(() => this.auth.deleteUser(uid));
  }
}

async function ignoreMissing(call: () => Promise<void>): Promise<void> {
  try {
    await call();
  } catch (error: unknown) {
    const missing =
      typeof error === 'object' &&
      error !== null &&
      'code' in error &&
      error.code === USER_NOT_FOUND;
    if (!missing) throw error;
  }
}
