import { type INestApplication, RequestMethod, ValidationPipe } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { NestExpressApplication } from '@nestjs/platform-express';
import helmet from 'helmet';

import type { EnvService } from '../../config/env.config';
import { AllExceptionsFilter } from '../errors/all-exceptions.filter';
import { validationExceptionFactory } from '../errors/validation-exception.factory';
import { readAppVersion } from '../../health/app-version';
import { REQUEST_ID_HEADER } from './request-id';
import { setupSwagger } from './swagger';

const BODY_LIMIT = '100kb';
export const API_PREFIX = 'v1';

/** Cross-cutting HTTP setup shared by `main.ts` and the e2e tests (SPEC §6.2, ADR 0025). */
export function configureApp(app: INestApplication): void {
  const express = app as NestExpressApplication;
  const config = app.get<EnvService>(ConfigService);

  // Everything lives under /v1 except the liveness probe.
  express.setGlobalPrefix(API_PREFIX, {
    exclude: [{ path: 'health', method: RequestMethod.GET }],
  });
  // Render terminates TLS one hop in front of us; trust exactly that hop for req.ip.
  express.set('trust proxy', 1);
  express.useBodyParser('json', { limit: BODY_LIMIT });
  express.use(helmet());
  express.enableCors({
    origin: [...config.get('CORS_ORIGINS', { infer: true })],
    exposedHeaders: [REQUEST_ID_HEADER, 'Retry-After'],
  });
  express.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      exceptionFactory: validationExceptionFactory,
    }),
  );
  express.useGlobalFilters(new AllExceptionsFilter());

  if (config.get('NODE_ENV', { infer: true }) !== 'production') {
    setupSwagger(app, readAppVersion());
  }
}
