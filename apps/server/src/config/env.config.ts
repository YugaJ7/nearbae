import { ConfigModule, ConfigService } from '@nestjs/config';

import { type Env, validateEnv } from './env.validation';

/** Typed accessor: `config.get('PORT', { infer: true })` returns `number`. */
export type EnvService = ConfigService<Env, true>;

/**
 * Global, validated configuration. The local `.env` is ignored under Jest (NODE_ENV=test) so tests
 * never pick up a developer's real secrets; real process env always wins over the file.
 */
export const EnvConfigModule = ConfigModule.forRoot({
  isGlobal: true,
  cache: true,
  envFilePath: '.env',
  ignoreEnvFile: process.env.NODE_ENV === 'test',
  validate: validateEnv,
});
