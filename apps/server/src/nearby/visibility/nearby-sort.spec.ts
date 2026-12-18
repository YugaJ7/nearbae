import { compareNearby, type SortableNearby } from './nearby-sort';

const at = (iso: string): Date => new Date(iso);

describe('compareNearby', () => {
  const base: SortableNearby = {
    closesMyGap: false,
    distanceM: 40,
    postedAt: at('2026-12-14T10:00:00Z'),
  };

  it('puts entries that close my gap first, even when farther away', () => {
    const same = { ...base, closesMyGap: true, distanceM: 90 };
    const other = { ...base, distanceM: 10 };
    expect([other, same].sort(compareNearby)).toEqual([same, other]);
  });

  it('then sorts by closest', () => {
    const near = { ...base, distanceM: 12 };
    const far = { ...base, distanceM: 48 };
    expect([far, near].sort(compareNearby)).toEqual([near, far]);
  });

  it('then by most recent', () => {
    const older = { ...base, postedAt: at('2026-12-14T09:00:00Z') };
    const newer = { ...base, postedAt: at('2026-12-14T09:30:00Z') };
    expect([older, newer].sort(compareNearby)).toEqual([newer, older]);
  });

  it('returns 0 for equal keys', () => {
    expect(compareNearby(base, { ...base })).toBe(0);
  });
});
