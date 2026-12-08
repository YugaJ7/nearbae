import { readFileSync } from 'node:fs';
import { join } from 'node:path';

/**
 * Version from apps/server/package.json. Resolved relative to this file, which sits one folder
 * below the package root in both `src/` (tests) and `dist/` (runtime).
 */
export function readAppVersion(
  packageJsonPath = join(__dirname, '..', '..', 'package.json'),
): string {
  try {
    const parsed = JSON.parse(readFileSync(packageJsonPath, 'utf8')) as { version?: unknown };
    return typeof parsed.version === 'string' ? parsed.version : '0.0.0';
  } catch {
    return '0.0.0';
  }
}
