/** Fields the §13 nearby order needs. */
export interface SortableNearby {
  readonly samePlatform: boolean;
  /**
   * Rounded distance as shown to the viewer. Sorting by the raw value would leak finer position
   * than the displayed step (security review), so ties inside one step fall back to recency.
   */
  readonly distanceM: number;
  readonly postedAt: Date;
}

/** SPEC §13: same platform first → closest → most recent. */
export function compareNearby(a: SortableNearby, b: SortableNearby): number {
  if (a.samePlatform !== b.samePlatform) {
    return a.samePlatform ? -1 : 1;
  }
  if (a.distanceM !== b.distanceM) {
    return a.distanceM - b.distanceM;
  }
  return b.postedAt.getTime() - a.postedAt.getTime();
}
