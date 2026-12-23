import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { ClientSession, Model, QueryFilter, Types, UpdateQuery } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { notFound, requireActiveMember } from './access/group-access';
import { GROUP_EVENTS, type GroupChange, type GroupEventsPort } from './events/group-events.port';
import { GROUP_MODEL, type Group, type GroupMemberDoc } from './group.schema';

/** What a decision function wants written, or `null` for an idempotent no-op. */
export interface GroupWrite {
  /** `$set` / `$push` / `$pull` etc.; `version` is incremented by the mutator. */
  readonly update: UpdateQuery<Group>;
  readonly change: GroupChange;
}

/**
 * Pure decision: inspect the current group (and the caller's active member entry), throw an
 * `AppException` when a guard fails, return the write. Must not do I/O.
 */
export type GroupDecision = (group: Group, me: GroupMemberDoc) => GroupWrite | null;

export interface MutateResult {
  readonly group: Group;
  /** `false` when the decision was a no-op (nothing written, no event). */
  readonly changed: boolean;
}

const MAX_ATTEMPTS = 3;

/**
 * Optimistic, version-guarded group writes (state-machines §3 "version rule"). Loads the group for
 * an active member (404 otherwise), runs the decision, and writes with `{_id, version, updatedAt}`
 * in the filter plus `$inc: {version: 1}`, so concurrent writers never lose an update; on a race it
 * re-reads and re-decides (guards are re-checked against fresh state). `updatedAt` also catches
 * unversioned writes (payment reminder `lastRemindedAt`, timer claims) that a decision rewriting the
 * whole `members` array would otherwise overwrite. Publishes `groupChanged` after a committed write.
 */
@Injectable()
export class GroupMutator {
  private readonly logger = new Logger(GroupMutator.name);

  constructor(
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @Inject(GROUP_EVENTS) private readonly events: GroupEventsPort,
  ) {}

  async mutate(
    groupId: Types.ObjectId,
    userId: Types.ObjectId,
    decide: GroupDecision,
    session?: ClientSession,
  ): Promise<MutateResult> {
    for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt += 1) {
      const current = await this.load(groupId, session);
      if (current === null) throw notFound();
      const me = requireActiveMember(current, userId);
      const write = decide(current, me);
      if (write === null) return { group: current, changed: false };

      const updated = await this.groups
        .findOneAndUpdate(writeFilter(current), withVersionBump(write.update), {
          returnDocument: 'after',
          session,
        })
        .lean<Group>()
        .exec();
      if (updated !== null) {
        if (session === undefined) await this.publish(updated, write.change);
        return { group: updated, changed: true };
      }
    }
    throw new AppException(
      'SERVICE_UNAVAILABLE',
      'The group is busy, try again',
      HttpStatus.SERVICE_UNAVAILABLE,
    );
  }

  /** For callers that ran `mutate` inside their own transaction: publish after commit. */
  async publish(group: Group, change: GroupChange): Promise<void> {
    try {
      await this.events.groupChanged(group, change);
    } catch (error: unknown) {
      this.logger.warn(
        { groupId: group._id.toHexString(), kind: change.kind, err: errorName(error) },
        'group event publish failed',
      );
    }
  }

  private async load(groupId: Types.ObjectId, session?: ClientSession): Promise<Group | null> {
    const query = this.groups.findById(groupId);
    if (session !== undefined) query.session(session);
    return query.lean<Group>().exec();
  }
}

/**
 * The optimistic-concurrency filter for a write decided on `current`. Mongoose stamps `updatedAt`
 * on every model update, so any write since the read (versioned or not) makes this filter miss.
 */
export function writeFilter(current: Group): QueryFilter<Group> {
  const filter: QueryFilter<Group> = { _id: current._id, version: current.version };
  return current.updatedAt instanceof Date ? { ...filter, updatedAt: current.updatedAt } : filter;
}

/** Adds `version: +1` to an update, keeping any other `$inc` fields. */
export function withVersionBump(update: UpdateQuery<Group>): UpdateQuery<Group> {
  const inc = (update.$inc ?? {}) as Record<string, number>;
  return { ...update, $inc: { ...inc, version: 1 } };
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.name : 'unknown';
}
