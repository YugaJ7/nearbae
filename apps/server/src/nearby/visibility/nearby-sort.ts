/** Fields the Nearby order needs (ADR 0033 #2). */
export interface SortableNearby {
  /** The entry's cart covers the viewer's gap. */
  readonly closesMyGap: boolean;
  /**
   * Rounded distance as shown to the viewer. Sorting by the raw value would leak finer position
   * than the displayed step (security review), so ties inside one step fall back to recency.
   */
  readonly distanceM: number;
  readonly postedAt: Date;
}

/** ADR 0033 #2: entries that close my gap first → closest → most recent. */
export function compareNearby(a: SortableNearby, b: SortableNearby): number {
  if (a.closesMyGap !== b.closesMyGap) {
    return a.closesMyGap ? -1 : 1;
  }
  if (a.distanceM !== b.distanceM) {
    return a.distanceM - b.distanceM;
  }
  return b.postedAt.getTime() - a.postedAt.getTime();
}
