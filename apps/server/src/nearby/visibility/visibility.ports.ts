import type { Types } from 'mongoose';

/**
 * Inputs to the nearby visibility rule (state-machines §1, ADR 0031) that live in other modules.
 * Each port returns user ids as hex strings.
 */

/** Users the given user blocked, or who blocked them (both directions, SPEC §13). */
export interface BlockLookup {
  blockedEitherWay(userId: Types.ObjectId): Promise<ReadonlySet<string>>;
}

/** Users currently in an active group with the given user (Phase 6 fills this in). */
export interface GroupPeerLookup {
  groupPeersOf(userId: Types.ObjectId): Promise<ReadonlySet<string>>;
}

/**
 * Authors hidden for one search: a request from `viewerIntentId` to them ended `declined` or `expired`
 * (Phase 5 fills this in). `viewersHidingAuthor` is the reverse lookup used by the fan-out.
 */
export interface HiddenTargetLookup {
  hiddenAuthorsFor(viewerIntentId: Types.ObjectId): Promise<ReadonlySet<string>>;
  viewerIntentsHidingAuthor(authorUserId: Types.ObjectId): Promise<ReadonlySet<string>>;
}

export const BLOCK_LOOKUP = Symbol('BLOCK_LOOKUP');
export const GROUP_PEER_LOOKUP = Symbol('GROUP_PEER_LOOKUP');
export const HIDDEN_TARGET_LOOKUP = Symbol('HIDDEN_TARGET_LOOKUP');

const EMPTY: ReadonlySet<string> = new Set<string>();

/** Until groups exist (Phase 6) nobody shares a group. */
export class NoGroupPeers implements GroupPeerLookup {
  groupPeersOf(): Promise<ReadonlySet<string>> {
    return Promise.resolve(EMPTY);
  }
}

/** Until requests exist (Phase 5) nobody is hidden for a search. */
export class NoHiddenTargets implements HiddenTargetLookup {
  hiddenAuthorsFor(): Promise<ReadonlySet<string>> {
    return Promise.resolve(EMPTY);
  }

  viewerIntentsHidingAuthor(): Promise<ReadonlySet<string>> {
    return Promise.resolve(EMPTY);
  }
}
