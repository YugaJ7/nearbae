import { FirebaseAdminAccounts } from './firebase-accounts';

function firebaseError(code: string): Error {
  return Object.assign(new Error(code), { code });
}

describe('FirebaseAdminAccounts', () => {
  function build(failure?: Error): { accounts: FirebaseAdminAccounts; calls: string[] } {
    const calls: string[] = [];
    const answer = (name: string) => (uid: string) => {
      calls.push(`${name}:${uid}`);
      return failure === undefined ? Promise.resolve() : Promise.reject(failure);
    };
    return {
      accounts: new FirebaseAdminAccounts({
        deleteUser: answer('delete'),
      }),
      calls,
    };
  }

  it('deletes the user', async () => {
    const { accounts, calls } = build();
    await accounts.deleteUser('uid-1');
    expect(calls).toEqual(['delete:uid-1']);
  });

  it('treats a user that is already gone as done', async () => {
    const { accounts } = build(firebaseError('auth/user-not-found'));
    await expect(accounts.deleteUser('uid-1')).resolves.toBeUndefined();
  });

  it('passes every other failure on, so the caller can retry', async () => {
    const { accounts } = build(firebaseError('auth/internal-error'));
    await expect(accounts.deleteUser('uid-1')).rejects.toThrow('auth/internal-error');
  });
});
