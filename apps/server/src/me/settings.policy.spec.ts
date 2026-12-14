import { HttpStatus } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';
import { assertWomenOnlyRadarAllowed } from './settings.policy';

describe('assertWomenOnlyRadarAllowed', () => {
  it('allows womenOnlyRadar: true for female users', () => {
    expect(() => {
      assertWomenOnlyRadarAllowed('female', true);
    }).not.toThrow();
  });

  it.each(['female', 'male', 'other', 'prefer_not', undefined] as const)(
    'allows womenOnlyRadar: false when gender is %p',
    (gender) => {
      expect(() => {
        assertWomenOnlyRadarAllowed(gender, false);
      }).not.toThrow();
    },
  );

  it.each(['male', 'other', 'prefer_not', undefined] as const)(
    'throws 403 WOMEN_ONLY_NOT_ALLOWED for womenOnlyRadar: true when gender is %p',
    (gender) => {
      let caught: unknown;
      try {
        assertWomenOnlyRadarAllowed(gender, true);
      } catch (error: unknown) {
        caught = error;
      }
      expect(caught).toBeInstanceOf(AppException);
      expect(caught).toMatchObject({
        code: 'WOMEN_ONLY_NOT_ALLOWED',
        status: HttpStatus.FORBIDDEN,
      });
    },
  );
});
