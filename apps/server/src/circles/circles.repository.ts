import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type PipelineStage, type Types, mongo } from 'mongoose';

import { CIRCLE_MODEL, type Circle, type CircleType, type GeoPoint } from './circle.schema';
import {
  MEMBERSHIP_MODEL,
  type Membership,
  type MembershipRole,
  type VerifiedBy,
} from './membership.schema';

export interface NewCircleData {
  readonly name: string;
  readonly type: CircleType;
  readonly city: string;
  readonly location: GeoPoint;
  readonly landmark?: string;
  readonly inviteCode: string;
  readonly emailDomains: readonly string[];
  readonly womenOnly: boolean;
  readonly adminIds: readonly Types.ObjectId[];
  readonly memberCount: number;
  readonly status: 'active';
  readonly createdBy: Types.ObjectId;
}

export interface NewMembershipData {
  readonly userId: Types.ObjectId;
  readonly circleId: Types.ObjectId;
  readonly role: MembershipRole;
  readonly verifiedBy: VerifiedBy;
}

export interface CircleSearchParams {
  readonly query?: string;
  readonly near?: { readonly lat: number; readonly lng: number };
  readonly excludeWomenOnly: boolean;
  readonly limit: number;
}

export interface CircleSearchHit {
  readonly circle: Circle;
  readonly distanceM: number | null;
}

const DUPLICATE_KEY = 11000;

function escapeRegex(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function isDuplicateKeyError(error: unknown): error is mongo.MongoServerError {
  return error instanceof mongo.MongoServerError && error.code === DUPLICATE_KEY;
}

/** Data access for `circles` and `memberships`. Returns plain (lean) documents. */
/** Nearby suggestions stop at 50 km: further circles are not "near" and must be found by name. */
export const NEAR_SEARCH_MAX_DISTANCE_M = 50_000;

@Injectable()
export class CirclesRepository {
  constructor(
    @InjectModel(CIRCLE_MODEL) private readonly circles: Model<Circle>,
    @InjectModel(MEMBERSHIP_MODEL) private readonly memberships: Model<Membership>,
  ) {}

  async findById(id: Types.ObjectId): Promise<Circle | null> {
    return this.circles.findById(id).lean<Circle>().exec();
  }

  async findActiveById(id: Types.ObjectId): Promise<Circle | null> {
    return this.circles.findOne({ _id: id, status: 'active' }).lean<Circle>().exec();
  }

  async findByIds(ids: readonly Types.ObjectId[]): Promise<Circle[]> {
    if (ids.length === 0) {
      return [];
    }
    return this.circles
      .find({ _id: { $in: [...ids] }, status: 'active' })
      .lean<Circle[]>()
      .exec();
  }

  async findActiveByInviteCode(inviteCode: string): Promise<Circle | null> {
    return this.circles.findOne({ inviteCode, status: 'active' }).lean<Circle>().exec();
  }

  async findActiveByEmailDomain(domain: string): Promise<Circle[]> {
    return this.circles.find({ status: 'active', emailDomains: domain }).lean<Circle[]>().exec();
  }

  async search(params: CircleSearchParams): Promise<CircleSearchHit[]> {
    const baseFilter: Record<string, unknown> = { status: 'active' };
    if (params.excludeWomenOnly) {
      baseFilter.womenOnly = { $ne: true };
    }
    const queryText = params.query?.trim();

    if (params.near !== undefined) {
      // Filter and bound inside $geoNear so a search never scans or sorts every circle.
      const pattern =
        queryText !== undefined && queryText.length > 0
          ? new RegExp(escapeRegex(queryText), 'i')
          : undefined;
      const pipeline: PipelineStage[] = [
        {
          $geoNear: {
            near: { type: 'Point', coordinates: [params.near.lng, params.near.lat] },
            distanceField: 'distanceM',
            spherical: true,
            maxDistance: NEAR_SEARCH_MAX_DISTANCE_M,
            query:
              pattern === undefined
                ? baseFilter
                : { ...baseFilter, $or: [{ name: pattern }, { landmark: pattern }] },
          },
        },
        { $limit: params.limit },
      ];

      const rows = await this.circles.aggregate<Circle & { distanceM: number }>(pipeline).exec();
      return rows.map(({ distanceM, ...circle }) => ({
        circle,
        distanceM,
      }));
    }

    if (queryText !== undefined && queryText.length > 0) {
      const filter = { ...baseFilter, $text: { $search: queryText } };
      const docs = await this.circles
        .find(filter, { score: { $meta: 'textScore' } })
        .sort({ score: { $meta: 'textScore' } })
        .limit(params.limit)
        .lean<Circle[]>()
        .exec();
      return docs.map((circle) => ({ circle, distanceM: null }));
    }

    const docs = await this.circles
      .find(baseFilter)
      .sort({ memberCount: -1 })
      .limit(params.limit)
      .lean<Circle[]>()
      .exec();
    return docs.map((circle) => ({ circle, distanceM: null }));
  }

  async createCircle(data: NewCircleData): Promise<Circle | 'duplicate_invite_code'> {
    try {
      const created = await this.circles.create(data);
      return created.toObject<Circle>();
    } catch (error: unknown) {
      if (isDuplicateKeyError(error) && 'inviteCode' in (error.keyPattern ?? {})) {
        return 'duplicate_invite_code';
      }
      throw error;
    }
  }

  async incrementMemberCount(circleId: Types.ObjectId, delta: 1 | -1): Promise<Circle | null> {
    return this.circles
      .findOneAndUpdate(
        { _id: circleId },
        { $inc: { memberCount: delta } },
        { returnDocument: 'after', lean: true },
      )
      .exec();
  }

  async setEmailDomains(
    circleId: Types.ObjectId,
    emailDomains: readonly string[],
  ): Promise<Circle | null> {
    return this.circles
      .findOneAndUpdate(
        { _id: circleId },
        { $set: { emailDomains } },
        { returnDocument: 'after', runValidators: true, lean: true },
      )
      .exec();
  }

  async removeAdminId(circleId: Types.ObjectId, userId: Types.ObjectId): Promise<void> {
    await this.circles.updateOne({ _id: circleId }, { $pull: { adminIds: userId } }).exec();
  }

  async findMembershipsByUser(userId: Types.ObjectId): Promise<Membership[]> {
    return this.memberships.find({ userId }).lean<Membership[]>().exec();
  }

  async findMembership(
    userId: Types.ObjectId,
    circleId: Types.ObjectId,
  ): Promise<Membership | null> {
    return this.memberships.findOne({ userId, circleId }).lean<Membership>().exec();
  }

  async findMembershipsForCircles(
    userId: Types.ObjectId,
    circleIds: readonly Types.ObjectId[],
  ): Promise<Membership[]> {
    if (circleIds.length === 0) {
      return [];
    }
    return this.memberships
      .find({ userId, circleId: { $in: [...circleIds] } })
      .lean<Membership[]>()
      .exec();
  }

  async countMemberships(userId: Types.ObjectId): Promise<number> {
    return this.memberships.countDocuments({ userId }).exec();
  }

  async countAdmins(circleId: Types.ObjectId): Promise<number> {
    return this.memberships.countDocuments({ circleId, role: 'admin' }).exec();
  }

  async countMembers(circleId: Types.ObjectId): Promise<number> {
    return this.memberships.countDocuments({ circleId }).exec();
  }

  async createMembership(data: NewMembershipData): Promise<Membership | 'already_member'> {
    try {
      const created = await this.memberships.create(data);
      return created.toObject<Membership>();
    } catch (error: unknown) {
      if (isDuplicateKeyError(error)) {
        return 'already_member';
      }
      throw error;
    }
  }

  async deleteMembership(
    userId: Types.ObjectId,
    circleId: Types.ObjectId,
  ): Promise<Membership | null> {
    return this.memberships.findOneAndDelete({ userId, circleId }).lean<Membership>().exec();
  }
}
