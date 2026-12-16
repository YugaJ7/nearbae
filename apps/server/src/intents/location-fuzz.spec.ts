import { LocationFuzzer, type LatLng } from './location-fuzz';

const ORIGIN: LatLng = { lat: 12.9716, lng: 77.5946 };
const EARTH_RADIUS_M = 6_371_000;

function distanceM(a: LatLng, b: LatLng): number {
  const toRad = (d: number): number => (d * Math.PI) / 180;
  const dLat = toRad(b.lat - a.lat);
  const dLng = toRad(b.lng - a.lng);
  const h =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.sqrt(h));
}

function sequence(...values: number[]): () => number {
  let i = 0;
  return () => values[i++ % values.length] ?? 0;
}

describe('LocationFuzzer', () => {
  it('returns the position unchanged when the radius is 0', () => {
    expect(new LocationFuzzer(0).fuzz(ORIGIN)).toEqual(ORIGIN);
  });

  it('moves a point by exactly the radius at the edge of the disk', () => {
    const fuzzer = new LocationFuzzer(25, sequence(0.999_999_999, 0.25));
    expect(distanceM(ORIGIN, fuzzer.fuzz(ORIGIN))).toBeCloseTo(25, 0);
  });

  it('keeps the centre when the random distance is 0', () => {
    const fuzzer = new LocationFuzzer(25, sequence(0, 0.5));
    expect(distanceM(ORIGIN, fuzzer.fuzz(ORIGIN))).toBeLessThan(0.01);
  });

  it('never moves a point further than the radius (crypto random)', () => {
    const fuzzer = new LocationFuzzer(25);
    for (let i = 0; i < 500; i += 1) {
      expect(distanceM(ORIGIN, fuzzer.fuzz(ORIGIN))).toBeLessThanOrEqual(25.01);
    }
  });

  it('draws a fresh offset per write, so the stored point is not the fix', () => {
    const fuzzer = new LocationFuzzer(25);
    const moved = new Set(Array.from({ length: 20 }, () => JSON.stringify(fuzzer.fuzz(ORIGIN))));
    expect(moved.size).toBeGreaterThan(1);
    expect(moved.has(JSON.stringify(ORIGIN))).toBe(false);
  });

  it('keeps coordinates valid near the poles and the antimeridian', () => {
    const fuzzer = new LocationFuzzer(50, sequence(0.999, 0.25));
    const moved = fuzzer.fuzz({ lat: 89.9999, lng: 179.9999 });
    expect(moved.lat).toBeLessThanOrEqual(90);
    expect(moved.lng).toBeGreaterThanOrEqual(-180);
    expect(moved.lng).toBeLessThan(180);
  });
});
