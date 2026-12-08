#!/usr/bin/env node
// PostToolUse(Edit|Write) hook: run `dart format` on an edited .dart file.
// Never fails the tool: always exits 0. ECC's own format hook covers JS/TS only.
'use strict';

const { spawnSync } = require('child_process');
const fs = require('fs');
const path = require('path');

/** @param {string} raw hook JSON from stdin */
function main(raw) {
  let input;
  try {
    input = JSON.parse(raw || '{}');
  } catch {
    return;
  }
  const file = input.tool_input && (input.tool_input.file_path || input.tool_input.path);
  if (typeof file !== 'string' || !file.endsWith('.dart') || !fs.existsSync(file)) return;
  if (/[\\/](\.dart_tool|build)[\\/]/.test(file) || /\.(g|freezed|config|gr)\.dart$/.test(file)) return;
  // Confine to the project and to a safe character set: shell: true is needed so Windows resolves
  // dart.bat, so the path must not carry shell metacharacters ($ ` % ! & | ; < > ^ quotes).
  const root = fs.realpathSync(process.env.CLAUDE_PROJECT_DIR || process.cwd());
  const real = fs.realpathSync(file);
  if (!real.toLowerCase().startsWith(root.toLowerCase() + path.sep.toLowerCase())) return;
  if (!/^[\w\-. \\/:()\[\]]+$/.test(real)) return;
  const result = spawnSync(`dart format "${real}"`, {
    shell: true,
    encoding: 'utf8',
    timeout: 30000,
  });
  if (result.status !== 0 && result.stderr) {
    process.stderr.write(`[dart-format] skipped: ${result.stderr.split('\n')[0]}\n`);
  }
}

let data = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (c) => (data += c));
process.stdin.on('end', () => {
  try {
    main(data);
  } finally {
    process.exit(0);
  }
});
