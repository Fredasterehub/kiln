import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const read = (...parts) => readFileSync(join(root, ...parts), 'utf8').replaceAll('\r\n', '\n');

const WORKERS = ['author', 'builder', 'checker', 'prover', 'scout', 'skeptic', 'witness'];
const AGENTS = ['coordinator', ...WORKERS].sort();

// What Claude Code reads from a plugin agent. It ignores anything else without a word.
const FIELDS = ['name', 'description', 'model', 'effort', 'maxTurns', 'autoCompactWindow', 'tools', 'disallowedTools',
  'skills', 'memory', 'background', 'omitClaudeMd', 'isolation', 'color', 'experimental'];

function agent(name) {
  const match = read('agents', `${name}.md`).match(/^---\n([\s\S]*?)\n---\n([\s\S]+)$/);
  assert.ok(match, `${name}.md has no frontmatter`);
  const fields = {};
  for (const line of match[1].split('\n')) {
    const at = line.indexOf(': ');
    assert.ok(at > 0, `${name}.md: unreadable line "${line}"`);
    const value = line.slice(at + 2);
    assert.ok(!value.includes(': '), `${name}.md: "${line}" breaks YAML; every field would be ignored`);
    fields[line.slice(0, at)] = value;
  }
  return { fields, body: match[2] };
}
const list = (value = '') => value.split(',').map((item) => item.trim());

test('the coordinator and its workers are there', () => {
  for (const name of AGENTS) assert.ok(existsSync(join(root, 'agents', `${name}.md`)), name);
});

for (const name of AGENTS) {
  test(`${name}: loads as written`, () => {
    const { fields, body } = agent(name);
    assert.equal(fields.name, name);
    assert.ok(fields.description, 'says when to use it');
    assert.match(fields.model, /^(opus|sonnet|fable|haiku)$/, 'an alias, never a dated model');
    for (const field of Object.keys(fields)) assert.ok(FIELDS.includes(field), `${field} is ignored in a plugin agent`);
    // It would branch from the remote default branch and miss every commit of the run.
    assert.equal(fields.isolation, undefined);
  });

  test(`${name}: the plugin files and agents it names exist`, () => {
    const { body } = agent(name);
    for (const [, path] of body.matchAll(/(templates\/[\w/-]+\.md)/g)) assert.ok(existsSync(join(root, path)), path);
    for (const [, path] of body.matchAll(/\$\{CLAUDE_PLUGIN_ROOT\}\/([\w/.-]+)/g)) assert.ok(existsSync(join(root, path)), path);
    for (const [, other] of body.matchAll(/`kiln:([a-z]+)`/g)) assert.ok(existsSync(join(root, 'agents', `${other}.md`)), other);
  });
}

test('workers start no agents, the coordinator can', () => {
  for (const name of WORKERS) assert.ok(list(agent(name).fields.disallowedTools).includes('Agent'), name);
  assert.ok(!list(agent('coordinator').fields.disallowedTools).includes('Agent'));
});

test('those who judge cannot edit', () => {
  for (const name of ['scout', 'skeptic', 'checker', 'prover', 'witness']) {
    assert.ok(list(agent(name).fields.disallowedTools).includes('Edit'), name);
  }
});

test('nothing in the room can stop the talk with a shell question that a file tool avoids', () => {
  const room = read('agents', 'facilitator.md').match(/^disallowedTools: (.*)$/m)[1];
  assert.ok(list(room).includes('Bash'));
  assert.match(read('skills', 'room', 'SKILL.md'), /^claude --bg .*--permission-mode MODE .*--disallowedTools "Bash\(mkdir \*\)"/m);
});

test('the orchestrator and the coordinator share the same endings', () => {
  const { body } = agent('coordinator');
  for (const ending of ['HANDOVER', 'PLAN READY', 'QUESTION', 'DELIVERED', 'STOPPED']) {
    assert.ok(body.includes(`- \`${ending}`), ending);
    assert.ok(read('skills', 'run', 'SKILL.md').includes(`| \`${ending}\` |`), ending);
  }
});

test('the rule about secrets stands where each one looks, so nobody has to pass it on', () => {
  const rule = /[Nn]ever open, quote or send (a secret|one) \(`\.env` files, keys, credentials, tokens\)/;
  for (const file of readdirSync(join(root, 'agents'))) assert.match(read('agents', file), rule, file);
  assert.match(read('templates', 'call.md'), rule);
  assert.match(read('skills', 'kiln', 'SKILL.md'), rule);
});

test('what a builder doubts has one place, and those who need it look there', () => {
  for (const name of ['builder', 'checker', 'coordinator']) assert.match(agent(name).body, /`## Left by the builder`/, name);
});

test('the evidence formats have an owner and their statuses stay out of the bookmark', () => {
  const example = (role) => JSON.parse(agent(role).body.match(/```json\n([\s\S]+?)\n```/)[1]);
  assert.deepEqual(Object.keys(example('checker')), ['ran', 'found', 'tried', 'untried']);
  assert.deepEqual(Object.keys(example('prover')), ['outcomes', 'directions']);
  assert.deepEqual(Object.keys(example('witness').outcomes[0]), ['promise', 'moment', 'observation']);
  assert.match(agent('coordinator').body, /gate\.sh" open NAME ROLE FAMILY/);
  assert.doesNotMatch(read('templates', 'status.md'), /^## Promises/m);
  assert.match(agent('checker').body, /^## The second look$/m);
  assert.match(read('templates', 'call.md'), /assigned finding with its ID and ordered cases/);
});

test('"stop" does not wait for the coordinator, and what it records lets the next session go on', () => {
  const run = read('skills', 'run', 'SKILL.md');
  assert.match(run, /^- \*\*"Stop",\*\* in any words: at once `TaskStop`/m);
  for (const text of [run, agent('coordinator').body, read('hooks', 'resume.sh')]) assert.match(text, /`Stopped:/);
});

test('what is sent to another family asks for nothing of Kiln', () => {
  const text = read('templates', 'call.md');
  assert.ok(!/CLAUDE_PLUGIN_ROOT|\bkiln (call|task|note|prove|step|status|seats)\b/.test(text));
  assert.match(text, /no other agent/);
  assert.match(text, /Thinker:/);
  assert.match(text, /Others: change no file/);
});

test('blanks in templates are well formed', () => {
  for (const file of readdirSync(join(root, 'templates'))) {
    const text = read('templates', file);
    assert.ok(text.includes('{{'), file);
    assert.equal(text.replace(/\{\{[^{}]+\}\}/g, '').match(/\{\{|\}\}/), null, file);
  }
});

test('the vision carries what the rest of the run looks for', () => {
  const vision = read('templates', 'vision.md');
  assert.match(vision, /\*\*P1\. /);
  assert.match(vision, /^See the plan first: \{\{yes\|no\}\}$/m);
  assert.ok(agent('coordinator').body.includes('See the plan first: yes'));
});

test('what is left of a subscription is the person\'s matter: only the doctor looks', () => {
  const pages = readdirSync(root, { recursive: true }).filter((f) => f.endsWith('.md') && !f.includes('doctor'));
  for (const page of pages) assert.doesNotMatch(readFileSync(join(root, page), 'utf8'), /quota|rate_limits|agy usage|used_percent/i, page);
});

test('the choice of seats holds in the room and in the build', () => {
  assert.match(agent('facilitator').body, /`\.kiln\/seats\.md`/);
  assert.match(agent('coordinator').body.replace(/\s+/g, ' '), /[Rr]ead both again before each call/);
});
