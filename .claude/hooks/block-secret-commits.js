#!/usr/bin/env node
// PreToolUse(Bash) hook: block `git add` / `git commit` that would stage secret files.
// Exit 2 = block (stderr is shown to Claude). Exit 0 = allow. Plain Node, no dependencies.
'use strict';

const { execSync } = require('child_process');
const path = require('path');

const SECRET_RULES = [
  { re: /^\.env(\..+)?$/i, allow: /^\.env\.example$/i, why: '.env file' },
  { re: /service[-_]?account.*\.json$/i, why: 'service-account JSON' },
  { re: /adminsdk.*\.json$/i, why: 'Firebase Admin SDK key (default download name)' },
  { re: /\.(jks|keystore|p8|p12|pfx|pem|key)$/i, why: 'keystore / private key' },
  { re: /^id_(rsa|ed25519|ecdsa)/i, why: 'SSH private key' },
  { re: /^\.npmrc$/i, why: '.npmrc (may hold registry tokens)' },
  { re: /^key\.properties$/i, why: 'Android signing key.properties' },
  { re: /^google-services\.json$/i, why: 'google-services.json (kept out of the public repo)' },
  { re: /^GoogleService-Info\.plist$/i, why: 'GoogleService-Info.plist' },
];

function secretReason(file) {
  const base = path.basename(file.trim().replace(/^"|"$/g, ''));
  for (const rule of SECRET_RULES) {
    if (rule.re.test(base) && !(rule.allow && rule.allow.test(base))) return rule.why;
  }
  return null;
}

function git(args) {
  try {
    return execSync(`git ${args}`, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
  } catch {
    return '';
  }
}

function lines(text) {
  return text.split(/\r?\n/).map((l) => l.trim()).filter(Boolean);
}

// Files `git add` would stage: explicit paths, or every changed/untracked non-ignored file for -A/./--all/-u.
function filesForAdd(argv) {
  const broad = argv.some((a) => ['-A', '--all', '.', '-u', '--update', '*', ':/'].includes(a));
  const explicit = argv.filter((a) => !a.startsWith('-'));
  const changed = lines(git('status --porcelain --untracked-files=all')).map((l) => l.slice(3));
  if (broad) return changed;
  // Explicit paths may be directories or globs: include changed files under them plus the literal args.
  const under = changed.filter((f) => explicit.some((p) => f === p || f.startsWith(p.replace(/\/?$/, '/'))));
  return [...explicit, ...under];
}

function filesForCommit(argv) {
  const staged = lines(git('diff --cached --name-only'));
  const all = argv.some((a) => a === '-a' || a === '--all' || /^-[a-zA-Z]*a[a-zA-Z]*$/.test(a));
  return all ? [...staged, ...lines(git('diff --name-only'))] : staged;
}

function gitSegments(command) {
  return command
    .split(/&&|\|\||;|\|/)
    .map((s) => s.trim().split(/\s+/))
    .filter((t) => t[0] === 'git')
    .map((t) => {
      // Skip git global options (-C <dir>, -c k=v, --git-dir=…, etc.) to find the subcommand.
      let i = 1;
      while (i < t.length && t[i].startsWith('-')) {
        i += t[i] === '-C' || t[i] === '-c' ? 2 : 1;
      }
      return ['git', ...t.slice(i)];
    })
    .filter((t) => t[1] === 'add' || t[1] === 'commit');
}

function main(raw) {
  let input;
  try {
    input = JSON.parse(raw || '{}');
  } catch {
    process.exit(0);
  }
  const command = (input.tool_input && input.tool_input.command) || '';
  const offenders = [];
  for (const [, sub, ...argv] of gitSegments(command)) {
    const files = sub === 'add' ? filesForAdd(argv) : filesForCommit(argv);
    for (const f of files) {
      const why = secretReason(f);
      if (why) offenders.push(`${f} (${why})`);
    }
  }
  if (offenders.length) {
    process.stderr.write(
      `Blocked: this git command would stage secret files:\n  - ${[...new Set(offenders)].join('\n  - ')}\n` +
        'Keep them git-ignored; commit only *.example files (spec §0.2, §17).\n',
    );
    process.exit(2);
  }
  process.exit(0);
}

let data = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (c) => (data += c));
process.stdin.on('end', () => main(data));
