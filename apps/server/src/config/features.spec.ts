import { AdminModule } from '../admin/admin.module';
import { CirclesModule } from '../circles/circles.module';
import { DevModule } from '../dev/dev.module';
import { devModules, featureModules } from './features';

describe('featureModules', () => {
  it('returns [CirclesModule, AdminModule] when circlesEnabled is true', () => {
    expect(featureModules(true)).toEqual([CirclesModule, AdminModule]);
  });

  it('returns [] when circlesEnabled is false', () => {
    expect(featureModules(false)).toEqual([]);
  });
});

describe('devModules', () => {
  it('returns [DevModule] when enabled is true', () => {
    expect(devModules(true)).toEqual([DevModule]);
  });

  it('returns [] when enabled is false', () => {
    expect(devModules(false)).toEqual([]);
  });
});
