import { roundApproxDistance, roundCoord, toCircleDetailDto, toCircleDto } from './circle.mapper';
import { storedCircle, storedMembership } from './testing/circle.fixtures';

describe('circle.mapper', () => {
  it('roundCoord rounds to 4 decimal places', () => {
    expect(roundCoord(28.633149)).toBe(28.6331);
    expect(roundCoord(77.446551)).toBe(77.4466);
    expect(roundCoord(-12.34567)).toBe(-12.3457);
  });

  it('roundApproxDistance rounds to the nearest 50 m', () => {
    expect(roundApproxDistance(0)).toBe(0);
    expect(roundApproxDistance(24)).toBe(0);
    expect(roundApproxDistance(25)).toBe(50);
    expect(roundApproxDistance(132)).toBe(150);
    expect(roundApproxDistance(174)).toBe(150);
    expect(roundApproxDistance(175)).toBe(200);
  });

  it('toCircleDto omits location, inviteCode, emailDomains, adminIds, and createdBy', () => {
    const circle = storedCircle({
      emailDomains: ['abes.ac.in'],
      landmark: 'Near gate 2',
    });
    const dto = toCircleDto(circle, { isMember: false, approxDistanceM: 150 });
    const record = dto as unknown as Record<string, unknown>;

    expect(dto).toEqual({
      id: circle._id.toString(),
      name: circle.name,
      type: circle.type,
      city: circle.city,
      landmark: 'Near gate 2',
      womenOnly: false,
      memberCount: 1,
      approxDistanceM: 150,
      joinByEmail: true,
      isMember: false,
    });
    expect('location' in record).toBe(false);
    expect('inviteCode' in record).toBe(false);
    expect('emailDomains' in record).toBe(false);
    expect('adminIds' in record).toBe(false);
    expect('createdBy' in record).toBe(false);
  });

  it('toCircleDto sets landmark null and joinByEmail false when absent/empty', () => {
    const circle = storedCircle({ landmark: undefined, emailDomains: [] });
    const dto = toCircleDto(circle, { isMember: true });
    expect(dto.landmark).toBeNull();
    expect(dto.joinByEmail).toBe(false);
    expect(dto.approxDistanceM).toBeNull();
    expect(dto.isMember).toBe(true);
  });

  it('toCircleDetailDto includes inviteCode and emailDomains only for admins', () => {
    const circle = storedCircle({ emailDomains: ['abes.ac.in'] });

    const memberDto = toCircleDetailDto(
      circle,
      storedMembership({ circleId: circle._id, role: 'member', verifiedBy: 'code' }),
    );
    const memberRecord = memberDto as unknown as Record<string, unknown>;
    expect(memberDto.myRole).toBe('member');
    expect(memberDto.verifiedBy).toBe('code');
    expect(memberDto.isMember).toBe(true);
    expect('inviteCode' in memberRecord).toBe(false);
    expect('emailDomains' in memberRecord).toBe(false);
    expect('location' in memberRecord).toBe(false);

    const adminDto = toCircleDetailDto(
      circle,
      storedMembership({ circleId: circle._id, role: 'admin', verifiedBy: 'admin' }),
    );
    expect(adminDto.myRole).toBe('admin');
    expect(adminDto.verifiedBy).toBe('admin');
    expect(adminDto.inviteCode).toBe(circle.inviteCode);
    expect(adminDto.emailDomains).toEqual(['abes.ac.in']);
    expect('location' in (adminDto as unknown as Record<string, unknown>)).toBe(false);
  });
});
