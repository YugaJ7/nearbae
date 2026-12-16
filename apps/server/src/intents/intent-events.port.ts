import type { Intent } from './intent.schema';

export const INTENT_EVENTS = Symbol('INTENT_EVENTS');

/** Port for intent lifecycle side effects (socket fan-out, expiry jobs). */
export interface IntentEventsPort {
  onIntentCreated(intent: Intent): void | Promise<void>;
  onIntentUpdated(intent: Intent, previous?: Intent): void | Promise<void>;
  onIntentRenewed(intent: Intent): void | Promise<void>;
  onIntentStopped(intent: Intent): void | Promise<void>;
  onIntentExpiring(intent: Intent, minutesLeft: number): void | Promise<void>;
  onIntentExpired(intent: Intent): void | Promise<void>;
}
