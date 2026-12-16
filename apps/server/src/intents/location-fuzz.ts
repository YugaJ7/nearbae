import { randomInt } from 'node:crypto';

import { Inject, Injectable, Optional } from '@nestjs/common';

/** Injection token for the fuzz radius in metres (`INTENT_LOCATION_FUZZ_M`, ADR 0031 #15). */
export const INTENT_LOCATION_FUZZ_M = Symbol('INTENT_LOCATION_FUZZ_M');

/** Injection token for a uniform random source in [0, 1); tests pass a fixed sequence. */
export const LOCATION_FUZZ_RANDOM = Symbol('LOCATION_FUZZ_RANDOM');

/** Default and upper bound of the fuzz radius in metres. */
export const DEFAULT_INTENT_LOCATION_FUZZ_M = 25;
export const MAX_INTENT_LOCATION_FUZZ_M = 50;

const METRES_PER_DEGREE_LAT = 111_320;
const RANDOM_RESOLUTION = 2 ** 32;
/** Keeps the longitude scale finite near the poles. */
const MIN_COS_LAT = 0.01;

/** A WGS84 position in degrees. */
export interface LatLng {
  readonly lat: number;
  readonly lng: number;
}

function cryptoRandom(): number {
  return randomInt(0, RANDOM_RESOLUTION) / RANDOM_RESOLUTION;
}

/**
 * Spatial cloaking for intent locations (ADR 0031 #15). Every location write is moved to a
 * uniformly random point within `radiusM` of the reported fix before it is stored, so the precise
 * fix is never persisted and trilateration from many viewer positions can only recover the moved
 * point. The offset is drawn once per write and stays fixed for the intent's life, so repeated
 * nearby queries cannot average it out; combined with the location-write limit (#13) an attacker
 * cannot force fresh draws either.
 */
@Injectable()
export class LocationFuzzer {
  private readonly random: () => number;

  constructor(
    @Inject(INTENT_LOCATION_FUZZ_M) private readonly radiusM: number,
    @Optional() @Inject(LOCATION_FUZZ_RANDOM) random?: () => number,
  ) {
    this.random = random ?? cryptoRandom;
  }

  /** Returns `position` moved by a random offset of at most `radiusM` metres. */
  fuzz(position: LatLng): LatLng {
    if (this.radiusM <= 0) return position;
    // sqrt keeps the point uniform over the disk, not clustered at the centre.
    const distanceM = Math.sqrt(this.random()) * this.radiusM;
    const bearing = this.random() * 2 * Math.PI;
    const cosLat = Math.max(Math.cos((position.lat * Math.PI) / 180), MIN_COS_LAT);
    const lat = position.lat + (distanceM * Math.cos(bearing)) / METRES_PER_DEGREE_LAT;
    const lng = position.lng + (distanceM * Math.sin(bearing)) / (METRES_PER_DEGREE_LAT * cosLat);
    return {
      lat: Math.min(Math.max(lat, -90), 90),
      lng: ((((lng + 180) % 360) + 360) % 360) - 180,
    };
  }
}
