import type { FirebaseError } from 'firebase-admin/app';
import type { BatchResponse, MulticastMessage, SendResponse } from 'firebase-admin/messaging';

/**
 * In-memory `Messaging` double for unit and e2e tests. Records every `sendEachForMulticast`
 * payload and can be configured to fail specific tokens or throw on the entire batch.
 */
export class FakeMessaging {
  // eslint-disable-next-line @typescript-eslint/no-deprecated
  readonly calls: MulticastMessage[] = [];
  private readonly tokenErrors = new Map<string, string>();
  private batchError: Error | undefined;

  failToken(token: string, code: string): void {
    this.tokenErrors.set(token, code);
  }

  failBatch(error: Error): void {
    this.batchError = error;
  }

  clear(): void {
    this.calls.length = 0;
    this.tokenErrors.clear();
    this.batchError = undefined;
  }

  // eslint-disable-next-line @typescript-eslint/no-deprecated
  sendEachForMulticast(message: MulticastMessage): Promise<BatchResponse> {
    this.calls.push(message);
    if (this.batchError !== undefined) {
      return Promise.reject(this.batchError);
    }

    // eslint-disable-next-line @typescript-eslint/no-deprecated
    const responses: SendResponse[] = message.tokens.map((token, index) => {
      const code = this.tokenErrors.get(token);
      if (code === undefined) {
        return { success: true, messageId: `fake-msg-${index}` };
      }
      const error: FirebaseError = {
        name: 'FirebaseError',
        code,
        message: `Simulated FCM error: ${code}`,
        hasCode: (target: string) => target === code,
        toJSON: () => ({ code }),
      };
      return { success: false, error };
    });

    const successCount = responses.filter((r) => r.success).length;
    return Promise.resolve({
      responses,
      successCount,
      failureCount: responses.length - successCount,
    });
  }
}
