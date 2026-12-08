import type { INestApplication } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';

export const SWAGGER_PATH = 'docs';

/**
 * Swagger UI at `/docs` (JSON at `/docs-json`) — development/test only (SPEC §6.2). The contract
 * source of truth stays docs/api/openapi.yaml; this generated view is a debugging aid.
 */
export function setupSwagger(app: INestApplication, version: string): void {
  const document = new DocumentBuilder()
    .setTitle('Nearbae API (generated)')
    .setVersion(version)
    .addBearerAuth()
    .build();
  SwaggerModule.setup(SWAGGER_PATH, app, () => SwaggerModule.createDocument(app, document));
}
