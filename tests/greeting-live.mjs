// Optional live check. Run with node tests/greeting-live.mjs [plugin-directory].
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const plugin = process.argv[2] ? resolve(process.argv[2]) : fileURLToPath(new URL('../plugins/kiln', import.meta.url));
const run = mkdtempSync(join(tmpdir(), 'kiln-greeting-'));
const env = { ...process.env, GIT_CEILING_DIRECTORIES: run, CLAUDE_CODE_DISABLE_FAST_MODE: '1' };
for (const name of ['CLAUDE_PROJECT_DIR', 'CLAUDECODE', 'ANTHROPIC_API_KEY', 'ANTHROPIC_AUTH_TOKEN',
  'ANTHROPIC_BASE_URL', 'CLAUDE_CODE_OAUTH_TOKEN', 'CLAUDE_CODE_USE_BEDROCK', 'CLAUDE_CODE_USE_VERTEX',
  'CLAUDE_CODE_USE_FOUNDRY']) delete env[name];

function claude(cwd, args) {
  const result = spawnSync('claude', args, { cwd, env, encoding: 'utf8', timeout: 60_000 });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr || result.stdout);
  return JSON.parse(result.stdout);
}

function greet(cwd) {
  const result = claude(cwd, ['-p', '--plugin-dir', plugin, '--model', 'claude-sonnet-5-6', '--effort', 'low',
    '--permission-mode', 'default', '--permission-prompts', 'none', '--disallowedTools', 'Agent',
    '--strict-mcp-config', '--setting-sources', '', '--no-session-persistence', '--output-format', 'json', '--', '/kiln']);
  assert.equal(result.subtype, 'success', result.result);
  assert.equal(result.is_error, false, result.result);
  assert.ok(result.num_turns > 0, result.result);
  assert.deepEqual(result.permission_denials, [], '/kiln needs permission before its first words');
  return result.result;
}

try {
  const auth = claude(run, ['auth', 'status', '--json']);
  assert.ok(auth.loggedIn && auth.authMethod === 'claude.ai' && auth.apiProvider === 'firstParty', 'This test uses a Claude subscription.');
  const empty = join(run, 'empty');
  mkdirSync(empty);
  const first = greet(empty);
  assert.match(first, /\bKiln\b/i);
  assert.match(first, /\?/);
  assert.deepEqual(readdirSync(empty), []);
  console.log('Empty folder: Kiln greeted in default mode.');

  const open = join(run, 'open');
  const status = join(open, '.kiln', 'status.md');
  const bookmark = 'Step: build, open\nNext: fit the compass\nWaiting for the person: Should the compass be brass or bronze?\n';
  mkdirSync(join(open, '.kiln'), { recursive: true });
  writeFileSync(status, bookmark);
  const greeting = greet(open);
  assert.match(greeting, /\bcompass\b/i);
  assert.match(greeting, /\b(?:brass|bronze)\b/i);
  assert.equal(readFileSync(status, 'utf8'), bookmark);
  assert.deepEqual(readdirSync(join(open, '.kiln')), ['status.md']);
  console.log('Open run: Kiln asked the recorded question in default mode.');
} finally {
  rmSync(run, { recursive: true });
}
