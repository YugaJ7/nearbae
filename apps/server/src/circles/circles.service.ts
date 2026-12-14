import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { User } from '../users/user.schema';
import { roundApproxDistance, roundCoord, toCircleDetailDto, toCircleDto } from './circle.mapper';
import type { Circle } from './circle.schema';
import {
  SEARCH_LIMIT_DEFAULT,
  type CircleCreateRequestDto,
  type CircleDetailDto,
  type CircleDetailListResponseDto,
  type CircleDto,
  type CircleListResponseDto,
  type InviteLinkDto,
  type SearchCirclesQueryDto,
} from './circles.dto';
import { CirclesRepository } from './circles.repository';
import { isFreeMailDomain } from './verification/email-domain';
import {
  CIRCLE_VERIFICATION,
  type CircleVerification,
} from './verification/circle-verification.port';

const MAX_INVITE_CODE_ATTEMPTS = 3;
const INVITE_LINK_BASE = 'https://nearbae-in.web.app/join';
const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;

/** Parses a `lat,lng` string into validated numeric coordinates. */
function parseNear(raw: string): { readonly lat: number; readonly lng: number } {
  const parts = raw.split(',');
  if (parts.length !== 2) {
    throw new AppException(
      'VALIDATION_FAILED',
      'near must be formatted as lat,lng',
      HttpStatus.BAD_REQUEST,
    );
  }
  const lat = Number(parts[0]);
  const lng = Number(parts[1]);
  if (
    !Number.isFinite(lat) ||
    !Number.isFinite(lng) ||
    lat < -90 ||
    lat > 90 ||
    lng < -180 ||
    lng > 180
  ) {
    throw new AppException(
      'VALIDATION_FAILED',
      'near coordinates are out of range',
      HttpStatus.BAD_REQUEST,
    );
  }
  return { lat, lng };
}

function parseObjectId(raw: string): Types.ObjectId {
  if (!OBJECT_ID_PATTERN.test(raw)) {
    throw new AppException(
      'VALIDATION_FAILED',
      'circleId must be a 24-character hex ObjectId',
      HttpStatus.BAD_REQUEST,
    );
  }
  return new Types.ObjectId(raw);
}

/** Circle discovery, creation, membership verification and invite links. */
/**
 * Email claims from the current ID token. Email-domain verification uses these, not the stored `user.email`,
 * so a changed Firebase email can never auto-join with the old address.
 */
export interface TokenEmail {
  readonly email?: string | null;
  readonly emailVerified: boolean;
}

@Injectable()
export class CirclesService {
  constructor(
    private readonly repository: CirclesRepository,
    @Inject(CIRCLE_VERIFICATION) private readonly verification: CircleVerification,
  ) {}

  async search(user: User, query: SearchCirclesQueryDto): Promise<CircleListResponseDto> {
    const near = query.near !== undefined ? parseNear(query.near) : undefined;
    const excludeWomenOnly = user.gender !== 'female';
    const limit = query.limit ?? SEARCH_LIMIT_DEFAULT;

    const hits = await this.repository.search({
      query: query.query,
      near,
      excludeWomenOnly,
      limit,
    });
    const memberships = await this.repository.findMembershipsForCircles(
      user._id,
      hits.map((h) => h.circle._id),
    );
    const memberSet = new Set(memberships.map((m) => m.circleId.toString()));

    const items = hits.map((hit) =>
      toCircleDto(hit.circle, {
        isMember: memberSet.has(hit.circle._id.toString()),
        approxDistanceM: hit.distanceM === null ? null : roundApproxDistance(hit.distanceM),
      }),
    );
    return { items };
  }

  async create(user: User, dto: CircleCreateRequestDto): Promise<CircleDetailDto> {
    const userId = user._id.toString();
    await this.verification.assertCanCreateCircle(userId);
    this.verification.assertCanJoin(user.gender, { womenOnly: dto.womenOnly });

    const location = {
      type: 'Point' as const,
      coordinates: [roundCoord(dto.location.lng), roundCoord(dto.location.lat)] as const,
    };

    let circle: Circle | null = null;
    for (let attempt = 0; attempt < MAX_INVITE_CODE_ATTEMPTS; attempt++) {
      const inviteCode = this.verification.generateInviteCode();
      const result = await this.repository.createCircle({
        name: dto.name,
        type: dto.type,
        city: dto.city,
        location,
        ...(dto.landmark !== undefined ? { landmark: dto.landmark } : {}),
        inviteCode,
        emailDomains: [],
        womenOnly: dto.womenOnly,
        adminIds: [user._id],
        memberCount: 1,
        status: 'active',
        createdBy: user._id,
      });
      if (result !== 'duplicate_invite_code') {
        circle = result;
        break;
      }
    }

    if (circle === null) {
      throw new AppException(
        'INTERNAL_ERROR',
        'Could not generate a unique invite code',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }

    const membership = await this.repository.createMembership({
      userId: user._id,
      circleId: circle._id,
      role: 'admin',
      verifiedBy: 'admin',
    });
    if (membership === 'already_member') {
      throw new AppException(
        'CIRCLE_ALREADY_MEMBER',
        'Already a member of this circle',
        HttpStatus.CONFLICT,
      );
    }
    return toCircleDetailDto(circle, membership);
  }

  async listMine(user: User): Promise<CircleDetailListResponseDto> {
    const memberships = await this.repository.findMembershipsByUser(user._id);
    if (memberships.length === 0) {
      return { items: [] };
    }
    const circles = await this.repository.findByIds(memberships.map((m) => m.circleId));
    const circleMap = new Map(circles.map((c) => [c._id.toString(), c]));

    const items: CircleDetailDto[] = [];
    for (const membership of memberships) {
      const circle = circleMap.get(membership.circleId.toString());
      if (circle !== undefined) {
        items.push(toCircleDetailDto(circle, membership));
      }
    }
    return { items };
  }

  async previewInvite(user: User, code: string): Promise<CircleDto> {
    const normalized = this.verification.normalizeInviteCode(code);
    const circle =
      normalized === null ? null : await this.repository.findActiveByInviteCode(normalized);
    await this.verification.checkInviteCode(user._id.toString(), circle, code);
    if (circle === null) {
      throw new AppException('CIRCLE_CODE_INVALID', 'Invalid invite code', HttpStatus.NOT_FOUND);
    }
    // Women-only circles are visible only to women (ADR 0019 #10), even with a valid code.
    this.verification.assertCanJoin(user.gender, circle);
    const membership = await this.repository.findMembership(user._id, circle._id);
    return toCircleDto(circle, { isMember: membership !== null, approxDistanceM: null });
  }

  async join(user: User, circleId: string, code: string): Promise<CircleDetailDto> {
    const objectId = parseObjectId(circleId);
    const circle = await this.repository.findActiveById(objectId);
    await this.verification.checkInviteCode(user._id.toString(), circle, code);
    if (circle === null) {
      throw new AppException('CIRCLE_CODE_INVALID', 'Invalid invite code', HttpStatus.NOT_FOUND);
    }

    this.verification.assertCanJoin(user.gender, circle);

    const existing = await this.repository.findMembership(user._id, circle._id);
    if (existing !== null) {
      throw new AppException(
        'CIRCLE_ALREADY_MEMBER',
        'Already a member of this circle',
        HttpStatus.CONFLICT,
      );
    }

    const membership = await this.repository.createMembership({
      userId: user._id,
      circleId: circle._id,
      role: 'member',
      verifiedBy: 'code',
    });
    if (membership === 'already_member') {
      throw new AppException(
        'CIRCLE_ALREADY_MEMBER',
        'Already a member of this circle',
        HttpStatus.CONFLICT,
      );
    }

    const updated = (await this.repository.incrementMemberCount(circle._id, 1)) ?? circle;
    return toCircleDetailDto(updated, membership);
  }

  /**
   * `POST /v1/circles/join-by-email`: joins every active circle for the caller's verified institutional domain.
   * 401 `EMAIL_NOT_VERIFIED` for an unverified email; 409 `EMAIL_DOMAIN_NO_MATCH` when the domain is webmail or
   * no circle lists it (already-joined circles count as matches).
   */
  async joinByEmail(user: User, token: TokenEmail): Promise<CircleDetailDto[]> {
    if (!token.emailVerified) {
      throw new AppException(
        'EMAIL_NOT_VERIFIED',
        'Verify your email first',
        HttpStatus.UNAUTHORIZED,
      );
    }
    const result = await this.joinMatchingDomain(user, token);
    if (result === null) {
      throw new AppException(
        'EMAIL_DOMAIN_NO_MATCH',
        'No circles match your verified email domain',
        HttpStatus.CONFLICT,
      );
    }
    return result;
  }

  /** Sign-in auto-join (ADR 0030 #7): never throws for "no match"; returns the ids of newly joined circles. */
  async autoJoinByEmail(user: User, token: TokenEmail): Promise<string[]> {
    const joined = (await this.joinMatchingDomain(user, token)) ?? [];
    return joined.map((circle) => circle.id);
  }

  /** `null` = no usable domain or no circle lists it. Women-only circles are skipped for non-female users. */
  private async joinMatchingDomain(
    user: User,
    token: TokenEmail,
  ): Promise<CircleDetailDto[] | null> {
    const domain = await this.verification.verifiedEmailDomain(token.email, token.emailVerified);
    if (domain === null) return null;
    const circles = await this.repository.findActiveByEmailDomain(domain);
    if (circles.length === 0) return null;

    const joined: CircleDetailDto[] = [];
    for (const circle of circles) {
      if (!canJoin(this.verification, user, circle)) continue;
      const membership = await this.repository.createMembership({
        userId: user._id,
        circleId: circle._id,
        role: 'member',
        verifiedBy: 'email',
      });
      if (membership === 'already_member') continue;
      const updated = (await this.repository.incrementMemberCount(circle._id, 1)) ?? circle;
      joined.push(toCircleDetailDto(updated, membership));
    }
    return joined;
  }

  /**
   * `PATCH /v1/admin/circles/{id}` (platform admin only, ADR 0024): replaces the circle's verified email domains.
   * Webmail domains → 400 `EMAIL_DOMAIN_NOT_ALLOWED`.
   */
  async setEmailDomains(circleId: string, domains: readonly string[]): Promise<CircleDetailDto> {
    const normalized = [...new Set(domains.map((d) => d.trim().toLowerCase()))];
    const webmail = normalized.filter((d) => isFreeMailDomain(d));
    if (webmail.length > 0) {
      throw new AppException(
        'EMAIL_DOMAIN_NOT_ALLOWED',
        'Public webmail domains cannot verify a circle',
        HttpStatus.BAD_REQUEST,
        { domains: webmail },
      );
    }
    const updated = await this.repository.setEmailDomains(parseObjectId(circleId), normalized);
    if (updated === null) {
      throw new AppException('NOT_FOUND', 'Circle not found', HttpStatus.NOT_FOUND);
    }
    return toPlatformAdminView(updated);
  }

  async leave(user: User, circleId: string): Promise<void> {
    const objectId = parseObjectId(circleId);
    const membership = await this.repository.findMembership(user._id, objectId);
    if (membership === null) {
      throw new AppException(
        'NOT_CIRCLE_MEMBER',
        'You are not a member of this circle',
        HttpStatus.NOT_FOUND,
      );
    }

    if (membership.role === 'admin') {
      const [adminCount, memberCount] = await Promise.all([
        this.repository.countAdmins(objectId),
        this.repository.countMembers(objectId),
      ]);
      if (adminCount <= 1 && memberCount > 1) {
        throw new AppException(
          'LAST_ADMIN',
          'The last admin cannot leave while other members remain',
          HttpStatus.CONFLICT,
        );
      }
    }

    const deleted = await this.repository.deleteMembership(user._id, objectId);
    if (deleted === null) {
      throw new AppException(
        'NOT_CIRCLE_MEMBER',
        'You are not a member of this circle',
        HttpStatus.NOT_FOUND,
      );
    }

    if (deleted.role === 'admin') {
      await this.repository.removeAdminId(objectId, user._id);
    }
    await this.repository.incrementMemberCount(objectId, -1);
  }

  async getInviteLink(user: User, circleId: string): Promise<InviteLinkDto> {
    const objectId = parseObjectId(circleId);
    const circle = await this.repository.findActiveById(objectId);
    if (circle === null) {
      throw new AppException('NOT_FOUND', 'Circle not found', HttpStatus.NOT_FOUND);
    }
    const membership = await this.repository.findMembership(user._id, objectId);
    if (membership === null) {
      throw new AppException(
        'NOT_CIRCLE_MEMBER',
        'Only circle members can access the invite link',
        HttpStatus.FORBIDDEN,
      );
    }
    return {
      code: circle.inviteCode,
      url: `${INVITE_LINK_BASE}/${circle.inviteCode}`,
    };
  }

  /** Number of circle memberships for a user (used for onboarding circle flag). */
  async countMemberships(userId: Types.ObjectId | string): Promise<number> {
    const objectId = typeof userId === 'string' ? new Types.ObjectId(userId) : userId;
    return this.repository.countMemberships(objectId);
  }
}

function canJoin(verification: CircleVerification, user: User, circle: Circle): boolean {
  try {
    verification.assertCanJoin(user.gender, circle);
    return true;
  } catch (error: unknown) {
    if (error instanceof AppException) return false;
    throw error;
  }
}

/** Platform admins see the circle like a circle admin (with invite code and domains). */
function toPlatformAdminView(circle: Circle): CircleDetailDto {
  const now = new Date();
  return toCircleDetailDto(circle, {
    _id: circle._id,
    userId: circle._id,
    circleId: circle._id,
    role: 'admin',
    verifiedBy: 'admin',
    createdAt: now,
    updatedAt: now,
  });
}
