import { HttpStatus } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { storedUser } from '../users/testing/user.fixtures';
import type { CirclesRepository } from './circles.repository';
import { CirclesService } from './circles.service';
import { storedCircle, storedMembership } from './testing/circle.fixtures';

function makeMocks() {
  const repository = {
    findById: jest.fn(),
    findActiveById: jest.fn(),
    findByIds: jest.fn(),
    findActiveByInviteCode: jest.fn(),
    findActiveByEmailDomain: jest.fn(),
    setEmailDomains: jest.fn(),
    search: jest.fn(),
    createCircle: jest.fn(),
    incrementMemberCount: jest.fn(),
    removeAdminId: jest.fn(),
    findMembershipsByUser: jest.fn(),
    findMembership: jest.fn(),
    findMembershipsForCircles: jest.fn(),
    countMemberships: jest.fn(),
    countAdmins: jest.fn(),
    countMembers: jest.fn(),
    createMembership: jest.fn(),
    deleteMembership: jest.fn(),
  };

  const verification = {
    generateInviteCode: jest.fn().mockReturnValue('7KQ2M9XR'),
    checkInviteCode: jest.fn().mockResolvedValue(undefined),
    normalizeInviteCode: jest.fn((raw: string) => raw.trim().toUpperCase()),
    assertCanJoin: jest.fn(),
    assertCanCreateCircle: jest.fn().mockResolvedValue(undefined),
    verifiedEmailDomain: jest.fn().mockResolvedValue('abes.ac.in'),
  };

  const service = new CirclesService(repository as unknown as CirclesRepository, verification);
  return { service, repository, verification };
}

describe('CirclesService', () => {
  describe('search', () => {
    it('omits women-only circles for non-female users and rounds approxDistanceM to 50 m', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser({ gender: 'male' });
      const circle = storedCircle({ emailDomains: ['abes.ac.in'] });
      repository.search.mockResolvedValue([{ circle, distanceM: 128 }]);
      repository.findMembershipsForCircles.mockResolvedValue([
        storedMembership({ userId: user._id, circleId: circle._id }),
      ]);

      const res = await service.search(user, {
        query: 'ABES',
        near: '28.6331,77.4465',
        limit: 10,
      });

      expect(repository.search).toHaveBeenCalledWith({
        query: 'ABES',
        near: { lat: 28.6331, lng: 77.4465 },
        excludeWomenOnly: true,
        limit: 10,
      });
      expect(res.items[0]?.approxDistanceM).toBe(150);
      expect(res.items[0]?.isMember).toBe(true);
      expect(res.items[0]?.joinByEmail).toBe(true);
      expect('inviteCode' in (res.items[0] as unknown as Record<string, unknown>)).toBe(false);
    });

    it('includes women-only circles for female users', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser({ gender: 'female' });
      repository.search.mockResolvedValue([]);
      repository.findMembershipsForCircles.mockResolvedValue([]);

      await service.search(user, {});

      expect(repository.search).toHaveBeenCalledWith({
        query: undefined,
        near: undefined,
        excludeWomenOnly: false,
        limit: 20,
      });
    });

    it('rejects out-of-range near coordinates with 400 VALIDATION_FAILED', async () => {
      const { service } = makeMocks();
      const user = storedUser({ gender: 'male' });

      await expect(service.search(user, { near: '99,77.4' })).rejects.toMatchObject({
        code: 'VALIDATION_FAILED',
      });
    });
  });

  describe('create', () => {
    it('checks limits, rounds coordinates to 4 decimals, retries duplicate inviteCode, creates admin membership', async () => {
      const { service, repository, verification } = makeMocks();
      const user = storedUser({ gender: 'female' });
      const created = storedCircle({
        createdBy: user._id,
        adminIds: [user._id],
        inviteCode: '9AB3CD4E',
        womenOnly: true,
      });
      verification.generateInviteCode
        .mockReturnValueOnce('DUP00001')
        .mockReturnValueOnce('9AB3CD4E');
      repository.createCircle
        .mockResolvedValueOnce('duplicate_invite_code')
        .mockResolvedValueOnce(created);
      repository.createMembership.mockResolvedValue(
        storedMembership({
          userId: user._id,
          circleId: created._id,
          role: 'admin',
          verifiedBy: 'admin',
        }),
      );

      const res = await service.create(user, {
        name: 'Sunrise Girls PG',
        type: 'pg',
        city: 'Ghaziabad',
        location: { lat: 28.633149, lng: 77.446551 },
        landmark: 'Gate 2',
        womenOnly: true,
      });

      expect(verification.assertCanCreateCircle).toHaveBeenCalledWith(user._id.toString());
      expect(verification.assertCanJoin).toHaveBeenCalledWith('female', { womenOnly: true });
      expect(repository.createCircle).toHaveBeenCalledTimes(2);
      expect(repository.createCircle).toHaveBeenLastCalledWith(
        expect.objectContaining({
          location: { type: 'Point', coordinates: [77.4466, 28.6331] },
          inviteCode: '9AB3CD4E',
          emailDomains: [],
          memberCount: 1,
          adminIds: [user._id],
        }),
      );
      expect(repository.createMembership).toHaveBeenCalledWith({
        userId: user._id,
        circleId: created._id,
        role: 'admin',
        verifiedBy: 'admin',
      });
      expect(res.myRole).toBe('admin');
      expect(res.verifiedBy).toBe('admin');
      expect(res.inviteCode).toBe('9AB3CD4E');
      expect(res.emailDomains).toEqual([]);
      expect('location' in (res as unknown as Record<string, unknown>)).toBe(false);
    });

    it('throws INTERNAL_ERROR if all 3 invite code attempts collide', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser({ gender: 'male' });
      repository.createCircle.mockResolvedValue('duplicate_invite_code');

      await expect(
        service.create(user, {
          name: 'Test',
          type: 'hostel',
          city: 'Ghaziabad',
          location: { lat: 28.6, lng: 77.4 },
          womenOnly: false,
        }),
      ).rejects.toMatchObject({ code: 'INTERNAL_ERROR' });
      expect(repository.createCircle).toHaveBeenCalledTimes(3);
    });
  });

  describe('previewInvite', () => {
    it('normalizes code, checks with port, and returns public Circle', async () => {
      const { service, repository, verification } = makeMocks();
      const user = storedUser();
      const circle = storedCircle({ inviteCode: '7KQ2M9XR' });
      repository.findActiveByInviteCode.mockResolvedValue(circle);
      repository.findMembership.mockResolvedValue(null);

      const res = await service.previewInvite(user, ' 7kq2m9xr ');

      expect(verification.normalizeInviteCode).toHaveBeenCalledWith(' 7kq2m9xr ');
      expect(repository.findActiveByInviteCode).toHaveBeenCalledWith('7KQ2M9XR');
      expect(verification.checkInviteCode).toHaveBeenCalledWith(
        user._id.toString(),
        circle,
        ' 7kq2m9xr ',
      );
      expect(res.id).toBe(circle._id.toString());
      expect(res.isMember).toBe(false);
      expect('inviteCode' in (res as unknown as Record<string, unknown>)).toBe(false);
    });
  });

  describe('join', () => {
    it('verifies code, checks gender, inserts membership, and increments memberCount', async () => {
      const { service, repository, verification } = makeMocks();
      const user = storedUser({ gender: 'male' });
      const circle = storedCircle({ memberCount: 3 });
      const updated = storedCircle({ ...circle, memberCount: 4 });
      repository.findActiveById.mockResolvedValue(circle);
      repository.findMembership.mockResolvedValue(null);
      repository.createMembership.mockResolvedValue(
        storedMembership({
          userId: user._id,
          circleId: circle._id,
          role: 'member',
          verifiedBy: 'code',
        }),
      );
      repository.incrementMemberCount.mockResolvedValue(updated);

      const res = await service.join(user, circle._id.toString(), '7KQ2M9XR');

      expect(verification.checkInviteCode).toHaveBeenCalledWith(
        user._id.toString(),
        circle,
        '7KQ2M9XR',
      );
      expect(verification.assertCanJoin).toHaveBeenCalledWith('male', circle);
      expect(repository.incrementMemberCount).toHaveBeenCalledWith(circle._id, 1);
      expect(res.memberCount).toBe(4);
      expect(res.myRole).toBe('member');
      expect(res.verifiedBy).toBe('code');
      expect('inviteCode' in (res as unknown as Record<string, unknown>)).toBe(false);
    });

    it('throws 409 CIRCLE_ALREADY_MEMBER when already a member', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser();
      const circle = storedCircle();
      repository.findActiveById.mockResolvedValue(circle);
      repository.findMembership.mockResolvedValue(
        storedMembership({ userId: user._id, circleId: circle._id }),
      );

      await expect(service.join(user, circle._id.toString(), '7KQ2M9XR')).rejects.toEqual(
        expect.objectContaining({
          code: 'CIRCLE_ALREADY_MEMBER',
          status: HttpStatus.CONFLICT,
        }),
      );
    });

    it('propagates 403 WOMEN_ONLY_NOT_ALLOWED from port', async () => {
      const { service, repository, verification } = makeMocks();
      const user = storedUser({ gender: 'male' });
      const circle = storedCircle({ womenOnly: true });
      repository.findActiveById.mockResolvedValue(circle);
      verification.assertCanJoin.mockImplementation(() => {
        throw new AppException('WOMEN_ONLY_NOT_ALLOWED', 'Women only', HttpStatus.FORBIDDEN);
      });

      await expect(service.join(user, circle._id.toString(), '7KQ2M9XR')).rejects.toMatchObject({
        code: 'WOMEN_ONLY_NOT_ALLOWED',
      });
    });
  });

  describe('joinByEmail', () => {
    it('throws 401 EMAIL_NOT_VERIFIED when email is unverified', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser({ email: 'a@abes.ac.in' });

      await expect(
        service.joinByEmail(user, { email: user.email, emailVerified: false }),
      ).rejects.toMatchObject({
        code: 'EMAIL_NOT_VERIFIED',
        status: HttpStatus.UNAUTHORIZED,
      });
      expect(repository.findActiveByEmailDomain).not.toHaveBeenCalled();
    });

    it('throws 409 EMAIL_DOMAIN_NO_MATCH when port returns null', async () => {
      const { service, verification } = makeMocks();
      const user = storedUser({ email: 'a@gmail.com' });
      verification.verifiedEmailDomain.mockResolvedValue(null);

      await expect(
        service.joinByEmail(user, { email: user.email, emailVerified: true }),
      ).rejects.toMatchObject({
        code: 'EMAIL_DOMAIN_NO_MATCH',
      });
    });

    it('joins eligible circles, skipping women-only for non-female and existing memberships', async () => {
      const { service, repository, verification } = makeMocks();
      const user = storedUser({ gender: 'male', email: 'a@abes.ac.in' });
      const openCircle = storedCircle({ name: 'Open', emailDomains: ['abes.ac.in'] });
      const womenCircle = storedCircle({
        name: 'Women',
        womenOnly: true,
        emailDomains: ['abes.ac.in'],
      });
      const existingCircle = storedCircle({ name: 'Existing', emailDomains: ['abes.ac.in'] });
      repository.findActiveByEmailDomain.mockResolvedValue([
        openCircle,
        womenCircle,
        existingCircle,
      ]);
      verification.assertCanJoin.mockImplementation(
        (gender: unknown, c: { womenOnly: boolean }) => {
          if (c.womenOnly && gender !== 'female') {
            throw new AppException('WOMEN_ONLY_NOT_ALLOWED', 'Women only', HttpStatus.FORBIDDEN);
          }
        },
      );
      repository.createMembership
        .mockResolvedValueOnce(
          storedMembership({
            userId: user._id,
            circleId: openCircle._id,
            role: 'member',
            verifiedBy: 'email',
          }),
        )
        .mockResolvedValueOnce('already_member');
      repository.incrementMemberCount.mockResolvedValue(
        storedCircle({ ...openCircle, memberCount: 2 }),
      );

      const joined = await service.joinByEmail(user, { email: user.email, emailVerified: true });

      expect(joined).toHaveLength(1);
      expect(joined[0]?.id).toBe(openCircle._id.toString());
      expect(joined[0]?.verifiedBy).toBe('email');
      expect(repository.createMembership).toHaveBeenCalledTimes(2);
    });
  });

  describe('autoJoinByEmail', () => {
    it('returns empty array when no institutional domain matches', async () => {
      const { service, verification } = makeMocks();
      const user = storedUser({ email: 'a@gmail.com' });
      verification.verifiedEmailDomain.mockResolvedValue(null);

      await expect(
        service.autoJoinByEmail(user, { email: user.email, emailVerified: true }),
      ).resolves.toEqual([]);
    });

    it('returns ids of newly joined circles and skips women-only for male users', async () => {
      const { service, repository, verification } = makeMocks();
      const user = storedUser({ gender: 'male', email: 'a@abes.ac.in' });
      const openCircle = storedCircle({ name: 'Open', emailDomains: ['abes.ac.in'] });
      const womenCircle = storedCircle({
        name: 'Women',
        womenOnly: true,
        emailDomains: ['abes.ac.in'],
      });
      repository.findActiveByEmailDomain.mockResolvedValue([openCircle, womenCircle]);
      verification.assertCanJoin.mockImplementation(
        (gender: unknown, c: { womenOnly: boolean }) => {
          if (c.womenOnly && gender !== 'female') {
            throw new AppException('WOMEN_ONLY_NOT_ALLOWED', 'Women only', HttpStatus.FORBIDDEN);
          }
        },
      );
      repository.createMembership.mockResolvedValue(
        storedMembership({
          userId: user._id,
          circleId: openCircle._id,
          role: 'member',
          verifiedBy: 'email',
        }),
      );
      repository.incrementMemberCount.mockResolvedValue(
        storedCircle({ ...openCircle, memberCount: 2 }),
      );

      await expect(
        service.autoJoinByEmail(user, { email: user.email, emailVerified: true }),
      ).resolves.toEqual([openCircle._id.toString()]);
      expect(repository.createMembership).toHaveBeenCalledTimes(1);
    });
  });

  describe('setEmailDomains', () => {
    it('lowercases, trims, dedupes domains and returns platform admin view', async () => {
      const { service, repository } = makeMocks();
      const circleId = new Types.ObjectId();
      const updated = storedCircle({
        _id: circleId,
        emailDomains: ['abes.ac.in', 'iitd.ac.in'],
        inviteCode: '7KQ2M9XR',
      });
      repository.setEmailDomains.mockResolvedValue(updated);

      const res = await service.setEmailDomains(circleId.toString(), [
        ' ABES.ac.in ',
        'abes.ac.in',
        'IITD.AC.IN',
      ]);

      expect(repository.setEmailDomains).toHaveBeenCalledWith(circleId, [
        'abes.ac.in',
        'iitd.ac.in',
      ]);
      expect(res.emailDomains).toEqual(['abes.ac.in', 'iitd.ac.in']);
      expect(res.inviteCode).toBe('7KQ2M9XR');
    });

    it.each(['gmail.com', 'yahoo.co.in', 'GMAIL.COM'])(
      'rejects webmail domain %s with 400 EMAIL_DOMAIN_NOT_ALLOWED',
      async (domain) => {
        const { service, repository } = makeMocks();

        await expect(
          service.setEmailDomains(new Types.ObjectId().toString(), [domain]),
        ).rejects.toMatchObject({
          code: 'EMAIL_DOMAIN_NOT_ALLOWED',
          status: HttpStatus.BAD_REQUEST,
        });
        expect(repository.setEmailDomains).not.toHaveBeenCalled();
      },
    );

    it('rejects invalid circleId with 400 VALIDATION_FAILED', async () => {
      const { service, repository } = makeMocks();

      await expect(service.setEmailDomains('not-an-id', ['abes.ac.in'])).rejects.toMatchObject({
        code: 'VALIDATION_FAILED',
        status: HttpStatus.BAD_REQUEST,
      });
      expect(repository.setEmailDomains).not.toHaveBeenCalled();
    });

    it('throws 404 NOT_FOUND when circle does not exist', async () => {
      const { service, repository } = makeMocks();
      repository.setEmailDomains.mockResolvedValue(null);

      await expect(
        service.setEmailDomains(new Types.ObjectId().toString(), ['abes.ac.in']),
      ).rejects.toMatchObject({
        code: 'NOT_FOUND',
        status: HttpStatus.NOT_FOUND,
      });
    });
  });

  describe('leave', () => {
    it('throws 404 NOT_CIRCLE_MEMBER when caller is not a member', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser();
      repository.findMembership.mockResolvedValue(null);

      await expect(service.leave(user, new Types.ObjectId().toString())).rejects.toMatchObject({
        code: 'NOT_CIRCLE_MEMBER',
      });
    });

    it('throws 409 LAST_ADMIN when sole admin tries to leave with other members remaining', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser();
      const circleId = new Types.ObjectId();
      repository.findMembership.mockResolvedValue(
        storedMembership({ userId: user._id, circleId, role: 'admin' }),
      );
      repository.countAdmins.mockResolvedValue(1);
      repository.countMembers.mockResolvedValue(2);

      await expect(service.leave(user, circleId.toString())).rejects.toMatchObject({
        code: 'LAST_ADMIN',
      });
      expect(repository.deleteMembership).not.toHaveBeenCalled();
    });

    it('allows sole admin to leave when they are the only member', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser();
      const circleId = new Types.ObjectId();
      const membership = storedMembership({ userId: user._id, circleId, role: 'admin' });
      repository.findMembership.mockResolvedValue(membership);
      repository.countAdmins.mockResolvedValue(1);
      repository.countMembers.mockResolvedValue(1);
      repository.deleteMembership.mockResolvedValue(membership);
      repository.incrementMemberCount.mockResolvedValue(null);

      await service.leave(user, circleId.toString());

      expect(repository.deleteMembership).toHaveBeenCalledWith(user._id, circleId);
      expect(repository.removeAdminId).toHaveBeenCalledWith(circleId, user._id);
      expect(repository.incrementMemberCount).toHaveBeenCalledWith(circleId, -1);
    });
  });

  describe('getInviteLink', () => {
    it('returns 403 NOT_CIRCLE_MEMBER for non-members', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser();
      const circle = storedCircle();
      repository.findActiveById.mockResolvedValue(circle);
      repository.findMembership.mockResolvedValue(null);

      await expect(service.getInviteLink(user, circle._id.toString())).rejects.toMatchObject({
        code: 'NOT_CIRCLE_MEMBER',
      });
    });

    it('returns code and url for members', async () => {
      const { service, repository } = makeMocks();
      const user = storedUser();
      const circle = storedCircle({ inviteCode: '7KQ2M9XR' });
      repository.findActiveById.mockResolvedValue(circle);
      repository.findMembership.mockResolvedValue(
        storedMembership({ userId: user._id, circleId: circle._id }),
      );

      await expect(service.getInviteLink(user, circle._id.toString())).resolves.toEqual({
        code: '7KQ2M9XR',
        url: 'https://nearbae-in.web.app/join/7KQ2M9XR',
      });
    });
  });

  it('countMemberships delegates to repository', async () => {
    const { service, repository } = makeMocks();
    const userId = new Types.ObjectId();
    repository.countMemberships.mockResolvedValue(2);

    await expect(service.countMemberships(userId.toString())).resolves.toBe(2);
    expect(repository.countMemberships).toHaveBeenCalledWith(userId);
  });

  it('derives the email domain from the current token, not the stored email', async () => {
    const { service, verification, repository } = makeMocks();
    repository.findActiveByEmailDomain.mockResolvedValue([]);
    const user = storedUser({ email: 'old@abes.ac.in' });
    await service.autoJoinByEmail(user, { email: 'new@other.edu', emailVerified: true });
    expect(verification.verifiedEmailDomain).toHaveBeenCalledWith('new@other.edu', true);
  });

  it('previewInvite hides a women-only circle from non-female users', async () => {
    const { service, repository, verification } = makeMocks();
    const circle = storedCircle({ womenOnly: true });
    repository.findActiveByInviteCode.mockResolvedValue(circle);
    verification.assertCanJoin.mockImplementation(() => {
      throw new AppException('WOMEN_ONLY_NOT_ALLOWED', 'Women only', HttpStatus.FORBIDDEN);
    });
    await expect(
      service.previewInvite(storedUser({ gender: 'male' }), circle.inviteCode),
    ).rejects.toMatchObject({ code: 'WOMEN_ONLY_NOT_ALLOWED' });
    expect(repository.findMembership).not.toHaveBeenCalled();
  });
});
