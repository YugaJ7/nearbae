import { readFileSync } from 'node:fs';
import { join } from 'node:path';

import { parse } from 'yaml';

import { ERROR_CODES } from './error-code';

interface OpenApiDoc {
  components: { schemas: { ErrorCode: { enum: string[] } } };
}

describe('ERROR_CODES', () => {
  it('mirrors the ErrorCode enum in docs/api/openapi.yaml exactly', () => {
    const specPath = join(__dirname, '..', '..', '..', '..', '..', 'docs', 'api', 'openapi.yaml');
    const doc = parse(readFileSync(specPath, 'utf8')) as OpenApiDoc;
    const openApiCodes = doc.components.schemas.ErrorCode.enum;

    expect([...ERROR_CODES].sort()).toEqual([...openApiCodes].sort());
    expect(new Set(ERROR_CODES).size).toBe(ERROR_CODES.length);
  });
});
