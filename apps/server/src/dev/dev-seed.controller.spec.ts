import { DevSeedController } from './dev-seed.controller';
import type { DevSeedRequestDto } from './dev-seed.dto';
import type { DevSeedService } from './dev-seed.service';

describe('DevSeedController', () => {
  it('delegates seed and clear to DevSeedService', async () => {
    const expected = { userIds: ['u1'], intentIds: ['i1'] };
    const seed = jest.fn().mockResolvedValue(expected);
    const clear = jest.fn().mockResolvedValue(undefined);
    const service = { seed, clear } as unknown as DevSeedService;

    const controller = new DevSeedController(service);
    const dto: DevSeedRequestDto = { lat: 28.6331, lng: 77.4465, count: 1 };

    await expect(controller.seed(dto)).resolves.toEqual(expected);
    expect(seed).toHaveBeenCalledWith(dto);

    await expect(controller.clear()).resolves.toBeUndefined();
    expect(clear).toHaveBeenCalledTimes(1);
  });
});
