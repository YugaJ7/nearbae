/**
 * Distance shown to other users (SPEC §13, ADR 0031 #8): 5 m steps up to 100 m, 10 m up to 200 m,
 * 50 m beyond, never below 5 m. Raw distances, coordinates and bearings never leave the server.
 */
const STEPS: readonly { readonly upToM: number; readonly stepM: number }[] = [
  { upToM: 100, stepM: 5 },
  { upToM: 200, stepM: 10 },
  { upToM: Number.POSITIVE_INFINITY, stepM: 50 },
];

export const MIN_SHOWN_DISTANCE_M = 5;
const LAST_STEP_M = 50;

export function roundDistanceM(rawM: number): number {
  if (!Number.isFinite(rawM) || rawM <= 0) {
    return MIN_SHOWN_DISTANCE_M;
  }
  const stepM = STEPS.find((s) => rawM <= s.upToM)?.stepM ?? LAST_STEP_M;
  const rounded = Math.round(rawM / stepM) * stepM;
  return Math.max(MIN_SHOWN_DISTANCE_M, rounded);
}
