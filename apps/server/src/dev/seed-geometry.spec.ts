import {
  EARTH_RADIUS_M,
  SEED_MAX_DISTANCE_M,
  SEED_MIN_DISTANCE_M,
  offsetPoint,
  randomSeedPoint,
} from './seed-geometry';

const DEG_TO_RAD = Math.PI / 180;

function haversineDistanceM(
  a: { readonly lat: number; readonly lng: number },
  b: { readonly lat: number; readonly lng: number },
): number {
  const dLat = (b.lat - a.lat) * DEG_TO_RAD;
  const dLng = (b.lng - a.lng) * DEG_TO_RAD;
  const lat1 = a.lat * DEG_TO_RAD;
  const lat2 = b.lat * DEG_TO_RAD;
  const sinDLat = Math.sin(dLat / 2);
  const sinDLng = Math.sin(dLng / 2);
  const h = sinDLat * sinDLat + Math.cos(lat1) * Math.cos(lat2) * sinDLng * sinDLng;
  return 2 * EARTH_RADIUS_M * Math.asin(Math.sqrt(h));
}

describe('seed-geometry', () => {
  const origin = { lat: 28.6331, lng: 77.4465 };

  it('offsetPoint places a point at the requested distance and bearing', () => {
    const north = offsetPoint(origin.lat, origin.lng, 200, 0);
    expect(north.lat).toBeGreaterThan(origin.lat);
    expect(north.lng).toBeCloseTo(origin.lng, 6);
    expect(haversineDistanceM(origin, north)).toBeCloseTo(200, 1);

    const east = offsetPoint(origin.lat, origin.lng, 300, 90);
    expect(east.lat).toBeCloseTo(origin.lat, 4);
    expect(east.lng).toBeGreaterThan(origin.lng);
    expect(haversineDistanceM(origin, east)).toBeCloseTo(300, 1);
  });

  it('offsetPoint normalizes longitude across the antimeridian', () => {
    const crossed = offsetPoint(0, 179.999, 500, 90);
    expect(crossed.lng).toBeGreaterThanOrEqual(-180);
    expect(crossed.lng).toBeLessThanOrEqual(180);
    expect(crossed.lng).toBeLessThan(0);
  });

  it('randomSeedPoint stays within 10-450 m for deterministic rng samples', () => {
    const samples = [0, 0.1, 0.25, 0.5, 0.75, 0.999999];
    for (const s1 of samples) {
      for (const s2 of samples) {
        let call = 0;
        const rng = () => (call++ === 0 ? s1 : s2);
        const pt = randomSeedPoint(origin.lat, origin.lng, rng);
        const dist = haversineDistanceM(origin, pt);
        expect(dist).toBeGreaterThanOrEqual(SEED_MIN_DISTANCE_M - 0.01);
        expect(dist).toBeLessThanOrEqual(SEED_MAX_DISTANCE_M + 0.01);
      }
    }
  });
});
