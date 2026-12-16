/** Mean Earth radius in metres (spherical model). */
export const EARTH_RADIUS_M = 6_371_000;
export const SEED_MIN_DISTANCE_M = 10;
export const SEED_MAX_DISTANCE_M = 450;

const DEG_TO_RAD = Math.PI / 180;
const RAD_TO_DEG = 180 / Math.PI;

export interface GeoPoint {
  readonly lat: number;
  readonly lng: number;
}

/**
 * Computes the destination point given a start coordinate, distance in metres,
 * and clockwise bearing in degrees from true north (spherical Earth model).
 */
export function offsetPoint(
  lat: number,
  lng: number,
  distanceM: number,
  bearingDeg: number,
): GeoPoint {
  const angularDistance = distanceM / EARTH_RADIUS_M;
  const bearingRad = bearingDeg * DEG_TO_RAD;
  const latRad = lat * DEG_TO_RAD;
  const lngRad = lng * DEG_TO_RAD;

  const sinLat = Math.sin(latRad);
  const cosLat = Math.cos(latRad);
  const sinDist = Math.sin(angularDistance);
  const cosDist = Math.cos(angularDistance);

  const destLatRad = Math.asin(sinLat * cosDist + cosLat * sinDist * Math.cos(bearingRad));
  const destLngRad =
    lngRad +
    Math.atan2(Math.sin(bearingRad) * sinDist * cosLat, cosDist - sinLat * Math.sin(destLatRad));

  const rawLngDeg = destLngRad * RAD_TO_DEG;
  const normalizedLng = ((((rawLngDeg + 180) % 360) + 360) % 360) - 180;

  return {
    lat: destLatRad * RAD_TO_DEG,
    lng: normalizedLng,
  };
}

/**
 * Generates a random point between 10 m and 450 m away from `{ lat, lng }`
 * at a random bearing in `[0, 360)`.
 */
export function randomSeedPoint(
  lat: number,
  lng: number,
  rng: () => number = Math.random,
): GeoPoint {
  const distanceM = SEED_MIN_DISTANCE_M + rng() * (SEED_MAX_DISTANCE_M - SEED_MIN_DISTANCE_M);
  const bearingDeg = rng() * 360;
  return offsetPoint(lat, lng, distanceM, bearingDeg);
}
