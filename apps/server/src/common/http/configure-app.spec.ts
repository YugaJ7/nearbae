import { type INestApplication, RequestMethod } from '@nestjs/common';
import { SwaggerModule } from '@nestjs/swagger';

import { API_PREFIX, configureApp } from './configure-app';
import { REQUEST_ID_HEADER } from './request-id';
import { SWAGGER_PATH, setupSwagger } from './swagger';

function makeFakeApp(nodeEnv: string) {
  const config = {
    get: jest.fn((key: string) => {
      if (key === 'CORS_ORIGINS') {
        return ['https://app.example.com'];
      }
      if (key === 'NODE_ENV') {
        return nodeEnv;
      }
      return undefined;
    }),
  };
  const app = {
    get: jest.fn(() => config),
    setGlobalPrefix: jest.fn(),
    set: jest.fn(),
    useBodyParser: jest.fn(),
    use: jest.fn(),
    enableCors: jest.fn(),
    useGlobalPipes: jest.fn(),
    useGlobalFilters: jest.fn(),
  };
  return { app, config };
}

describe('configureApp', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('configures global prefix, security, CORS, pipes, filters, and swagger outside production', () => {
    const setupSpy = jest.spyOn(SwaggerModule, 'setup').mockImplementation(() => undefined);
    const { app } = makeFakeApp('test');

    configureApp(app as unknown as INestApplication);

    expect(app.setGlobalPrefix).toHaveBeenCalledWith(API_PREFIX, {
      exclude: [{ path: 'health', method: RequestMethod.GET }],
    });
    expect(app.set).toHaveBeenCalledWith('trust proxy', 1);
    expect(app.useBodyParser).toHaveBeenCalledWith('json', { limit: '100kb' });
    expect(app.use).toHaveBeenCalledTimes(1);
    expect(app.enableCors).toHaveBeenCalledWith({
      origin: ['https://app.example.com'],
      exposedHeaders: [REQUEST_ID_HEADER, 'Retry-After'],
    });
    expect(app.useGlobalPipes).toHaveBeenCalledTimes(1);
    expect(app.useGlobalFilters).toHaveBeenCalledTimes(1);
    expect(setupSpy).toHaveBeenCalledWith(SWAGGER_PATH, app, expect.any(Function));
  });

  it('skips swagger setup in production', () => {
    const setupSpy = jest.spyOn(SwaggerModule, 'setup').mockImplementation(() => undefined);
    const { app } = makeFakeApp('production');

    configureApp(app as unknown as INestApplication);

    expect(setupSpy).not.toHaveBeenCalled();
  });
});

describe('setupSwagger', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('registers swagger document factory at /docs', () => {
    const fakeDoc = { info: { title: 'x' } };
    const createDocSpy = jest
      .spyOn(SwaggerModule, 'createDocument')
      .mockReturnValue(fakeDoc as never);
    const setupSpy = jest.spyOn(SwaggerModule, 'setup').mockImplementation(() => undefined);
    const app = {} as INestApplication;

    setupSwagger(app, '1.2.3');

    expect(setupSpy).toHaveBeenCalledWith(SWAGGER_PATH, app, expect.any(Function));
    const factory = setupSpy.mock.calls[0]?.[2] as () => unknown;
    expect(factory()).toBe(fakeDoc);
    expect(createDocSpy).toHaveBeenCalledTimes(1);
  });
});
