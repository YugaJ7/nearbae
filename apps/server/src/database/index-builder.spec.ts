import { Logger } from '@nestjs/common';
import type { Connection } from 'mongoose';

import type { EnvService } from '../config/env.config';
import { IndexBuilder } from './index-builder';

function setup(nodeEnv: string) {
  const createIndexes = jest.fn().mockResolvedValue(undefined);
  const connection = {
    modelNames: () => ['Intent', 'Notification'],
    model: () => ({ createIndexes }),
  } as unknown as Connection;
  const builder = new IndexBuilder(connection, { get: () => nodeEnv } as unknown as EnvService);
  return { builder, createIndexes };
}

describe('IndexBuilder', () => {
  beforeEach(() => {
    jest.spyOn(Logger.prototype, 'log').mockImplementation();
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it.each(['development', 'test'])('leaves indexes to Mongoose in %s', (nodeEnv) => {
    const { builder, createIndexes } = setup(nodeEnv);
    builder.onApplicationBootstrap();
    expect(createIndexes).not.toHaveBeenCalled();
  });

  it('creates the indexes when the production server starts', () => {
    const { builder, createIndexes } = setup('production');
    builder.onApplicationBootstrap();
    expect(createIndexes).toHaveBeenCalled();
  });

  it('logs a failing model and still builds the others', async () => {
    const error = jest.spyOn(Logger.prototype, 'error').mockImplementation();
    const { builder, createIndexes } = setup('production');
    createIndexes.mockRejectedValueOnce(Object.assign(new Error('conflict'), { code: 85 }));

    await expect(builder.build()).resolves.toBeUndefined();

    expect(createIndexes).toHaveBeenCalledTimes(2);
    expect(error).toHaveBeenCalledTimes(1);
    expect(error).toHaveBeenCalledWith(
      expect.objectContaining({ model: 'Intent', code: 85 }),
      'index creation failed',
    );
  });
});
