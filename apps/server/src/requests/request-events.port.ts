import type { Types } from 'mongoose';

import type { Group } from '../groups/group.schema';
import type { Intent } from '../intents/intent.schema';
import type { Request } from './request.schema';

/** What an accept did to groups: a new `host_needed` group of two, or one member joined. */
export type AcceptMembership =
  { readonly kind: 'created' } | { readonly kind: 'joined'; readonly joinerId: Types.ObjectId };

/** What one accept changed, for the realtime/FCM fan-out (realtime-events §3.4, §3.5). */
export interface AcceptOutcome {
  readonly request: Request;
  /** The group after the committed write (`version` 1 when created, else bumped by the join). */
  readonly group: Group;
  readonly membership: AcceptMembership;
  /** Intents that left `active` (snapshots taken **before** their location was unset). */
  readonly endedIntents: readonly Intent[];
  /** Other pending requests this accept cancelled (`group_joined` / `group_full`). */
  readonly cancelled: readonly Request[];
}

/**
 * Side effects of request transitions (socket + FCM, and the group side of an accept).
 * Implementations must never throw into the request path: the state change is already committed
 * when these run.
 */
export interface RequestEventsPort {
  onRequestCreated(request: Request): Promise<void>;
  /** `declined`, `expired` or `cancelled`. */
  onRequestResolved(request: Request): Promise<void>;
  onRequestAccepted(outcome: AcceptOutcome): Promise<void>;
}

export const REQUEST_EVENTS = Symbol('REQUEST_EVENTS');
