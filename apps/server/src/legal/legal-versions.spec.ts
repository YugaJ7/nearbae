import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import { PRIVACY_VERSION, TERMS_VERSION } from '../app-config/app-config.defaults';

const REPO_ROOT = resolve(__dirname, '../../../..');

function readFrontMatterVersion(relativePath: string): string {
  const fullPath = resolve(REPO_ROOT, relativePath);
  const content = readFileSync(fullPath, 'utf8');
  const frontMatter = /^---\r?\n([\s\S]*?)\r?\n---/.exec(content);
  if (frontMatter?.[1] === undefined) {
    throw new Error(`Missing leading YAML front-matter block in ${relativePath}`);
  }
  const versionLine = /^version:\s*(.+?)\s*$/m.exec(frontMatter[1]);
  if (versionLine?.[1] === undefined) {
    throw new Error(`Missing "version:" line in front-matter of ${relativePath}`);
  }
  return versionLine[1].replace(/^['"]|['"]$/g, '');
}

describe('Legal document versions (ADR 0028 item 4)', () => {
  it('TERMS_VERSION matches web/legal/terms.md front-matter', () => {
    expect(TERMS_VERSION).toBe(readFrontMatterVersion('web/legal/terms.md'));
  });

  it('PRIVACY_VERSION matches web/legal/privacy.md front-matter', () => {
    expect(PRIVACY_VERSION).toBe(readFrontMatterVersion('web/legal/privacy.md'));
  });
});
