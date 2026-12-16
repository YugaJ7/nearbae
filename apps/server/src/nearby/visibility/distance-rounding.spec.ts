import { MIN_SHOWN_DISTANCE_M, roundDistanceM } from './distance-rounding';

describe('roundDistanceM', () => {
  it.each([
    [0, 5],
    [-3, 5],
    [Number.NaN, 5],
    [1, 5],
    [7.4, 5],
    [7.6, 10],
    [28, 30],
    [99, 100],
    [100, 100],
    [101, 100],
    [104, 100],
    [106, 110],
    [199, 200],
    [200, 200],
    [201, 200],
    [224, 200],
    [226, 250],
    [480, 500],
    [500, 500],
  ])('rounds %p m to %p m', (raw, shown) => {
    expect(roundDistanceM(raw)).toBe(shown);
  });

  it('never returns less than the minimum', () => {
    expect(roundDistanceM(0.1)).toBe(MIN_SHOWN_DISTANCE_M);
  });

  it('always returns a multiple of 5 (OpenAPI multipleOf: 5)', () => {
    for (let raw = 0; raw <= 600; raw += 0.7) {
      expect(roundDistanceM(raw) % 5).toBe(0);
    }
  });
});
