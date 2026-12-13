import { AppConfigController } from './app-config.controller';
import type { AppConfigDto } from './app-config.dto';
import type { AppConfigService } from './app-config.service';

describe('AppConfigController', () => {
  it('delegates getConfig to AppConfigService', () => {
    const config = { minAppVersion: '1.0.0' } as unknown as AppConfigDto;
    const getConfig = jest.fn(() => config);
    const service = { getConfig } as unknown as AppConfigService;

    const controller = new AppConfigController(service);
    expect(controller.getConfig()).toBe(config);
    expect(getConfig).toHaveBeenCalledTimes(1);
  });
});
