import type { Group } from '../groups/group.schema';
import type { Intent } from '../intents/intent.schema';
import type { Request } from './request.schema';

/** What one accept changed, for the realtime/FCM fan-out (realtime-events §3.4, §3.5). */
export interface AcceptOutcome {
  readonly request: Request;
  readonly group: Group;
  /** Intents that left `active` (snapshots taken **before** their location was unset). */
  readonly endedIntents: readonly Intent[];
  /** Other pending requests this accept cancelled (`group_joined` / `group_full`). */
  readonly cancelled: readonly Request[];
}

/**
 * Side effects of request transitions (socket + FCM). Implementations must never throw into the
 * request path: the state change is already committed when these run.
 */
export interface RequestEventsPort {
  onRequestCreated(request: Request): Promise<void>;
  /** `declined`, `expired` or `cancelled`. */
  onRequestResolved(request: Request): Promise<void>;
  onRequestAccepted(outcome: AcceptOutcome): Promise<void>;
}

export const REQUEST_EVENTS = Symbol('REQUEST_EVENTS');
