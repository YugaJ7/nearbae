import type { Types } from 'mongoose';

import type { Intent } from '../../intents/intent.schema';
import type { Group, GroupCloseReason } from '../group.schema';

/** What changed in a `group.updated` event (realtime-events §3.5; ADR 0034). */
export const GROUP_CHANGE_KINDS = [
  'created',
  'member_joined',
  'member_left',
  'host_changed',
  'host_needed',
  'meeting_point',
  'items_changed',
  'payment',
  'item_unavailable',
  'order_placed',
  'received',
] as const;
export type GroupChangeKind = (typeof GROUP_CHANGE_KINDS)[number];

export interface GroupChange {
  readonly kind: GroupChangeKind;
  /** Who acted; `null` for system changes (timers). */
  readonly actorId: Types.ObjectId | null;
  /** The member the change is about (payment target, unavailable item owner, leaver). */
  readonly targetId?: Types.ObjectId;
}

/** A group that was closed and deleted (ADR 0034 #1). */
export interface GroupClosed {
  /** The last snapshot before deletion. */
  readonly group: Group;
  readonly reason: GroupCloseReason;
  /** Active members at close → their rating prompt id (only for `completed`). */
  readonly ratingPromptIds: ReadonlyMap<string, string>;
  /** Intents with this `groupId` that the close ended (pre-update snapshots, for the nearby fan-out). */
  readonly endedIntents: readonly Intent[];
}

export const GROUP_EVENTS = Symbol('GROUP_EVENTS');

/**
 * Side effects after a committed group write: socket rooms + `group.updated`, pushes, nearby
 * fan-out. Implementations must never throw into the caller (log and continue).
 */
export interface GroupEventsPort {
  groupChanged(group: Group, change: GroupChange): Promise<void>;
  groupClosed(closed: GroupClosed): Promise<void>;
}

/** Default binding until the realtime/push adapters are wired. */
export class NoopGroupEvents implements GroupEventsPort {
  async groupChanged(): Promise<void> {
    // intentionally empty
  }

  async groupClosed(): Promise<void> {
    // intentionally empty
  }
}
