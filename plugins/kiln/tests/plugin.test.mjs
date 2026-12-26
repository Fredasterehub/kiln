import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { after, test } from 'node:test';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const text = (...p) => readFileSync(join(root, ...p), 'utf8');
const { hooks } = JSON.parse(text('hooks', 'hooks.json'));
const made = [];
after(() => made.forEach((dir) => rmSync(dir, { recursive: true, force: true })));

/** A project folder with these files under .kiln/. */
function project(files) {
  const dir = mkdtempSync(join(tmpdir(), 'kiln été '));
  made.push(dir);
  for (const [name, body] of Object.entries(files)) {
    mkdirSync(dirname(join(dir, '.kiln', name)), { recursive: true });
    writeFileSync(join(dir, '.kiln', name), body);
  }
  return dir;
}

/** Runs a hook's command the way Claude Code does: through sh, with its two paths in the environment. */
function run(event, dir, env = {}, plugin = root) {
  const command = hooks[event][0].hooks[0].command.replaceAll('${CLAUDE_PLUGIN_ROOT}', plugin);
  return spawnSync('sh', ['-c', command], { cwd: dir, encoding: 'utf8', input: '{}', env: { ...process.env, CLAUDE_PROJECT_DIR: dir, ...env } });
}

const jsonl = (...events) => events.map((event) => JSON.stringify(event) + '\n').join('');
const said = (text) => jsonl({ type: 'item.completed', item: { type: 'agent_message', text } }, { type: 'turn.completed' });
test('the gate reads evidence and calls, and the main Stop hook reports the handover', () => {
  assert.deepEqual(Object.keys(hooks).sort(), ['SessionStart', 'Stop']);
  const end = spawnSync('bash', [join(root, '../../tests/finish.sh')], {
    encoding: 'utf8', env: { ...process.env, KILN_KEPT_RUNS: '' },
  });
  assert.equal(end.status, 0, end.stdout + end.stderr);
});

test('the kept runs and the real archived answers are replayed', {
  skip: process.env.KILN_KEPT_RUNS ? false : 'Set KILN_KEPT_RUNS to the preserved runs.',
}, () => {
  const kept = process.env.KILN_KEPT_RUNS;
  const real = process.env.KILN_REAL_RUNS || join(dirname(kept), 'gate-real-answers');
  const end = spawnSync(process.execPath, [join(root, '../../tests/gate-archives.mjs'), kept, real], { encoding: 'utf8' });
  assert.equal(end.status, 0, end.stdout + end.stderr);
});

test('an open run is pointed at, an empty folder is quiet', () => {
  assert.match(run('SessionStart', project({ 'status.md': 'Step: build, open\n' })).stdout, /status\.md[^]*\/kiln/);
  assert.equal(run('SessionStart', project({})).stdout, '');
});

test('a completed status is quiet even after delivery has been moved aside', () => {
  const dir = project({ 'status.md': 'Step: deliver, done\r\n', 'past/1/delivery.md': 'Open the app.\n' });
  assert.equal(run('SessionStart', dir).stdout, '');
});

test('the story follows the file through the scoped skill name, the only form that fires', () => {
  const [story] = JSON.parse(text('monitors', 'monitors.json'));
  assert.equal(story.when, 'on-skill-invoke:kiln:run');
  // The same pipeline, reading the file once instead of following it.
  const words = ['step', 'task', 'review', 'failure', 'recut', 'milestone', 'promise', 'note', 'question', 'done', 'stepwise'];
  const dir = project({ 'story.md': words.map((word) => `10:01 ${word}: x\n`).join('') });
  const told = spawnSync('sh', ['-c', story.command.replace('tail -n 0 -F', 'cat')], { cwd: dir, encoding: 'utf8' }).stdout;
  assert.deepEqual(told.trim().split('\n').map((line) => line.slice(6, -3)), words.slice(0, 8));
});

const viewer = join(root, 'viewer.pl');
const claude = (content, stop_reason) => ({ type: 'assistant', message: { content, stop_reason } });
const message = (text) => ({ type: 'item.completed', item: { type: 'agent_message', text } });
const state = (name) => `\x1b]7501;state=${name}\x1b\\`;

// Drive the next poll without waiting and distinguish an error pane that stays open from a clean exit.
function follow(files, file, job, next = 'die "unexpected extra poll";') {
  const dir = project(files);
  writeFileSync(join(dir, 'ViewerPoll.pm'), `package ViewerPoll;
    BEGIN {
      *CORE::GLOBAL::sleep = sub ($) {
        exit 23 if $_[0] == 60;
        ${next}
      };
    }
    1;
  `);
  const result = spawnSync('perl', ['-I', dir, '-MViewerPoll', viewer, '--show', 'GPT works: notes', `.kiln/${file}`, ...(job ? [job] : [])], {
    cwd: dir, encoding: 'utf8', timeout: 5000,
  });
  assert.equal(result.stderr, '');
  return result;
}

function ledger(role, answer) {
  return JSON.stringify({ answers: [{ name: 'job', role, answer }] });
}

test('a worker pane appends Claude messages and handback once, with no tools or terminal controls', () => {
  const { status, stdout } = follow({ 'work.output': jsonl(
    claude([{ type: 'text', text: '\x1b[31mOpening the notes.\x1b[0m' }]),
    claude([{ type: 'tool_use', name: 'Bash', input: { command: 'cat /secret/file' } }]),
    claude([{ type: 'text', text: 'One note was found.' }]),
    claude([{ type: 'tool_use', name: 'SubagentHandback', input: { message: 'One note was found.' } }]),
  ) }, 'work.output');
  assert.equal(status, 0);
  assert.equal(stdout, '\x1b]2;GPT works: notes\x1b\\' + state('working') +
    '\x1b[1mGPT works: notes\x1b[22m\n\nOpening the notes.\n\nOne note was found.\n' + state('done'));
});

test('a live Codex pane waits for a whole record and prints plain words once', () => {
  const ending = jsonl(message('The note is ready.'), message('{"found":[]}'), { type: 'turn.completed' });
  const split = 24;
  const result = follow({
    'calls/work.jsonl': jsonl(message('I am reading.')) + ending.slice(0, split),
    'rest': ending.slice(split), 'calls/work.md': 'The note is ready.',
  }, 'calls/work.jsonl', undefined, `
    open my $from, '<', '.kiln/rest' or die $!;
    open my $stream, '>>', '.kiln/calls/work.jsonl' or die $!;
    print {$stream} <$from>;
    open my $exit, '>', '.kiln/calls/work.exit' or die $!;
    print {$exit} "0\\n";
  `);
  assert.equal(result.status, 0);
  assert.match(result.stdout, /I am reading\.\n\nThe note is ready\.\n/);
  assert.equal(result.stdout.split('I am reading.').length, 2);
  assert.doesNotMatch(result.stdout, /found/);
  assert.ok(result.stdout.endsWith(state('done')));
});

test('Antigravity prints its assembled words without repeating the result', () => {
  const result = follow({ 'calls/work.jsonl': text('tests', 'antigravity.jsonl'), 'calls/work.exit': '0\n' }, 'calls/work.jsonl');
  assert.equal(result.status, 0);
  assert.equal(result.stdout.split('[config.txt](file:///work/config.txt) sets the port to `4817`.').length, 2);
  assert.ok(result.stdout.endsWith(state('done')));
});

test('a checker prints the filed work, findings, retries and omissions', () => {
  const result = follow({ 'facts.json': ledger('checker', {
    ran: 'I ran the Saturday cases.', found: [{ observation: 'The last digit was lost.' }],
    tried: [{ finding: 'review-1', cases: ['broke'], reason: 'The total still shifts.' }],
    untried: [{ promise: 'P2', reason: 'The printer was offline.' }],
  }) }, 'check.output', 'job');
  assert.equal(result.status, 23, 'the failed pane is still following');
  for (const words of ['I ran the Saturday cases.', 'The last digit was lost.', 'The total still shifts.', 'Not tried P2. The printer was offline.']) {
    assert.ok(result.stdout.includes(words), words);
  }
  assert.match(result.stdout, /\x1b\[31m✗ The last digit was lost\.\x1b\[39m/);
  assert.ok(result.stdout.endsWith(state('error')));
  assert.doesNotMatch(result.stdout, /state=done|Check filed/);
});

test('provers and witnesses report every filed outcome', () => {
  for (const [role, outcomes, failure] of [
    ['prover', [{ promise: 'P1', result: 'shown', observation: 'The note appeared.' },
      { promise: 'P2', result: 'not_shown', observation: 'The printer was offline.' }], /P2 \(not shown\)/],
    ['witness', [{ promise: 'P1', moment: '0:15', observation: 'The note appeared.' },
      { promise: 'P2', moment: 'unseen', observation: 'The printout was out of shot.' }], /P2 \(unseen\)/],
  ]) {
    const result = follow({ 'facts.json': ledger(role, { outcomes }) }, 'work.output', 'job');
    assert.equal(result.status, 23);
    assert.match(result.stdout, /P1 .*The note appeared/);
    assert.match(result.stdout, failure);
    assert.ok(result.stdout.endsWith(state('error')));
  }
  const result = follow({ 'facts.json': ledger('prover', {
    outcomes: [{ promise: 'P1', result: 'shown', observation: 'The note appeared.' }],
  }) }, 'proof.output', 'job');
  assert.equal(result.status, 0);
  assert.match(result.stdout, /P1 \(shown\)\. The note appeared\./);
  assert.ok(result.stdout.endsWith(state('done')));
});

test('a failed call stays red with its diagnosis before any filing', () => {
  const result = follow({ 'calls/work.exit': '7\n', 'calls/work.reason': 'The Codex call failed.\nUsage limit.\n' }, 'calls/work.jsonl', 'job');
  assert.equal(result.status, 23);
  assert.match(result.stdout, /\x1b\[31m✗ The Codex call failed\.\nUsage limit\.\x1b\[39m/);
  assert.ok(result.stdout.endsWith(state('error')));
});

test('a stopped call closes plainly', () => {
  const result = follow({ 'calls/work.exit': '143\n' }, 'calls/work.jsonl', 'job');
  assert.equal(result.status, 0);
  assert.ok(result.stdout.endsWith('Stopped.\n'));
  assert.ok(!result.stdout.includes(state('done')) && !result.stdout.includes(state('error')));
});

test('an ending without an answer stays red', () => {
  const ended = claude([{ type: 'text', text: 'I am done.' }], 'end_turn');
  const broke = { ...claude([{ type: 'text', text: 'API Error: overloaded' }], 'stop_sequence'), isApiErrorMessage: true };
  for (const [files, file, job, words] of [
    [{ 'calls/work.exit': '0\n', 'calls/work.jsonl': said('I am done.'), 'calls/work.md': 'I am done.' }, 'calls/work.jsonl', 'job', 'No answer filed.'],
    [{ 'calls/work.exit': '0\n' }, 'calls/work.jsonl', undefined, 'The call ended without a complete answer.'],
    [{ 'work.output': jsonl(ended) }, 'work.output', 'job', 'No answer filed.'],
    [{ 'work.output': jsonl(broke) }, 'work.output', undefined, 'API Error: overloaded'],
  ]) {
    const result = follow(files, file, job, 'exit 23 if $main::polls++;');
    assert.equal(result.status, 23, words);
    assert.ok(result.stdout.endsWith(`\x1b[31m✗ ${words}\x1b[39m\n` + state('error')), words);
  }
});

test('a Claude worker taken up again is at work until he files', () => {
  const ended = claude([{ type: 'tool_use', name: 'SubagentHandback', input: { message: 'I looked once.' } }]);
  const result = { type: 'user', message: { content: [{ type: 'tool_result', content: 'ok' }] } };
  const again = { type: 'user', message: { content: 'Look at the mending.' } };
  const { status, stdout } = follow({
    'work.output': jsonl(ended, result), again: jsonl(again), facts: ledger('checker', { ran: 'I looked again.', found: [], tried: [], untried: [] }),
  }, 'work.output', 'job', `
    if (!$main::polls++) { system 'cat .kiln/again >> .kiln/work.output' }
    else { rename '.kiln/facts', '.kiln/facts.json' }
  `);
  assert.equal(status, 0);
  assert.ok(stdout.endsWith('\x1b[31m✗ No answer filed.\x1b[39m\n' + state('error') + state('working') + '\nI looked again.\n' + state('done')), JSON.stringify(stdout));
});

test('Herdr opens each worker in its step and uses native story and room commands', () => {
  const dir = project({ 'status.md': 'Herdr: t4f\n' });
  const log = join(dir, 'launch');
  writeFileSync(join(dir, 'hc'), `#!/bin/sh
case "$1" in
  get)
    if [ "$2" = t4f ]; then
      printf '%s\\n' '{"state":"live","labels":{"herdr.space":"s","herdr.tab":"home"}}'
    elif [ "$2" = t3 ]; then
      printf '%s\\n' '{"state":"finished","labels":{"herdr.space":"s","herdr.tab":"home"}}'
    elif [ "$2" = kiln-t4f-kiln ]; then
      printf '%s\\n' '{"state":"live"}'
    fi;;
  run)
    [ "$HC_TERMINAL_ID" = t4f ] || exit 1
    printf '%s\\0' "$@" >> "${log}"
    [ "$6" != kiln-t4f-kiln ];;
esac
`, { mode: 0o755 });
  const open = (...args) => {
    writeFileSync(log, '');
    const result = spawnSync('perl', [viewer, ...args], {
      cwd: dir, encoding: 'utf8', env: { ...process.env, HC_TERMINAL_ID: 't9', PATH: `${dir}:${process.env.PATH}` },
    });
    assert.equal(result.status, 0);
    const argv = readFileSync(log, 'utf8').split('\0').slice(0, -1);
    const name = argv[argv.indexOf('--name') + 1];
    assert.equal(result.stdout, `in view ${name}\n`);
    assert.ok(argv.includes('--rm') && argv.includes('--no-notify'));
    return { name, labels: argv.filter((arg) => arg.startsWith('herdr.')), command: argv.slice(argv.indexOf('--') + 1) };
  };
  const first = open('build', 'Claude builds: a note', '/a file.output');
  const second = open('build', 'GPT checks: a note', '.kiln/calls/look.jsonl', 'check');
  assert.match(first.name, /^claude-builds-a-note-/);
  assert.notEqual(first.name, open('build', 'Claude builds: a note', '/another file.output').name);
  assert.match(open('build', 'Строит: заметку', '/a file.output').name, /^[a-z0-9]/);
  assert.deepEqual(first.labels, ['herdr.space=s', 'herdr.tab=kiln-t4f-build']);
  assert.deepEqual(second.labels, first.labels);
  assert.deepEqual(second.command.slice(2), ['--show', 'GPT checks: a note', '.kiln/calls/look.jsonl', 'check']);
  assert.deepEqual(first.command.slice(-1), ['/a file.output']);
  const story = open('kiln');
  assert.deepEqual(story.labels, ['herdr.space=s', 'herdr.tab=home']);
  assert.deepEqual(story.command, ['tail', '-n', '+1', '-F', '.kiln/story.md']);
  const room = open('room', 'room1');
  assert.deepEqual(room.command, ['claude', 'attach', 'room1']);
  assert.ok(!existsSync(join(dir, '.kiln/views')));
  // Without its own live terminal nothing opens, least of all in another's window.
  for (const herdr of ['no', 't2', 't3']) {
    writeFileSync(join(dir, '.kiln/status.md'), `Herdr: ${herdr}\n`);
    writeFileSync(log, '');
    const { stdout } = spawnSync('perl', [viewer, 'kiln'], { cwd: dir, encoding: 'utf8', env: { ...process.env, HC_TERMINAL_ID: 't1', PATH: `${dir}:${process.env.PATH}` } });
    assert.deepEqual([stdout, readFileSync(log, 'utf8')], ['', ''], herdr);
  }
});

test('every plugin file a page names exists', () => {
  const pages = readdirSync(root, { recursive: true }).filter((f) => f.endsWith('.md'));
  for (const page of pages) {
    for (const [, path] of text(page).matchAll(/\$\{CLAUDE_PLUGIN_ROOT\}\/([\w./-]*\w)/g)) {
      assert.ok(existsSync(join(root, path)), `${page} names ${path}`);
    }
  }
});

test('the manifests agree on the version, and their descriptions name no model number', () => {
  const plugin = JSON.parse(text('.claude-plugin', 'plugin.json'));
  const market = JSON.parse(text('..', '..', '.claude-plugin', 'marketplace.json'));
  assert.deepEqual([market.version, market.plugins[0].version], [plugin.version, plugin.version]);
  assert.doesNotMatch(plugin.description + market.plugins[0].description, /(GPT|Claude|Gemini|Antigravity|Opus|Sonnet|Fable)[- ]?\d/i);
});

test('the recipes use the caller and it leaves the real exit code, also when stopped', () => {
  for (const [name, binary, family] of [['codex', 'codex', 'gpt'], ['antigravity', 'agy', 'antigravity']]) {
    const recipe = text('recipes', `${name}.md`).match(/```bash\n(.*)\n```/)[1].replace('PLUGIN', root);
    const dir = project({});
    const run = (callName, script) => {
      mkdirSync(join(dir, '.kiln/calls'), { recursive: true });
      writeFileSync(join(dir, '.kiln/calls', `${callName}.brief.md`), 'Synthetic prompt.');
      writeFileSync(join(dir, binary), `#!/bin/sh\nif [ "$1" = login ]; then echo "Logged in using ChatGPT"; exit 0; fi\n${script}\n`, { mode: 0o755 });
      const command = recipe.replace('NAME', callName).replace('JOB', '-');
      const end = spawnSync('bash', ['-c', command], { cwd: dir, encoding: 'utf8', env: { ...process.env, PATH: `${dir}:${process.env.PATH}` } });
      const status = readFileSync(join(dir, '.kiln/calls', `${callName}.exit`), 'utf8');
      return [end.status, status];
    };
    assert.deepEqual(run('error', 'exit 7'), [7, '7\n'], family);
    assert.deepEqual(run('empty', 'exit 0'), [1, '1\n'], family);
    assert.deepEqual(run('stopped', 'kill -TERM $$'), [143, '143\n'], family);
    assert.deepEqual(run('error', 'exit 0'), [1, '7\n'], 'a call name cannot overwrite an existing result');
  }
});

// Claude Code's matching, as its permission page gives it: `*` is any text, and each part of a pipe needs its own rule.
const grants = (skill) => [...text('skills', skill, 'SKILL.md').match(/^allowed-tools: (.*)$/m)[1].matchAll(/Bash\(([^()]*)\)/g)]
  .map((found) => new RegExp(`^${found[1].replace(/[.+?^${}()|[\]\\]/g, '\\$&').replace(/ \*$/, '( .*)?').replaceAll('*', '.*')}$`));
const granted = (skill, command) => grants(skill).some((rule) => rule.test(command));

test('the commands the skills tell to run are granted', () => {
  assert.ok(granted('run', 'pgrep -af calls/x[.]'));
  // `ls -A .kiln` only reads, and the target of `cat >> .kiln/words.md` falls under the Edit rule: both ran without a question in
  // Claude Code 2.1.358, default mode; without the Edit rule the second was refused.
  for (const skill of ['kiln', 'room', 'run']) assert.match(text('skills', skill, 'SKILL.md'), /^allowed-tools: .*\bEdit\(\.kiln\/\*\*\)/m, skill);
  for (const command of ['claude --bg x', 'claude auth status', 'command -v git codex agy hc', 'mkdir -p .kiln/past/1']) assert.ok(granted('room', command), command);
  const command = text('skills', 'doctor', 'SKILL.md').match(/```bash\n(ls -t .*)\n```/)[1];
  assert.doesNotMatch(command, /\bwhile\b|IFS=/);   // a loop over IFS is asked about, whatever the rules say
  for (const part of command.split(' | ')) assert.ok(granted('doctor', part), part);
  // And it still finds the newest limits, in a home with a space in its name.
  const dir = project({ 'fake': '' });
  const day = join(dir, 'sessions/2026/12/26');
  mkdirSync(day, { recursive: true });
  const line = (at, used) => `{"timestamp":"${at}","rate_limits":{"limit_id":"codex","primary":{"used_percent":${used}}}}\n`;
  writeFileSync(join(day, 'rollout-a.jsonl'), line('2026-12-26T09:00', 1) + line('2026-12-26T12:00', 7));
  writeFileSync(join(day, 'rollout-b.jsonl'), line('2026-12-26T10:00', 3));
  const found = spawnSync('bash', ['-c', command], { encoding: 'utf8', env: { ...process.env, CODEX_HOME: dir } });
  assert.equal(found.stdout.trim(), '"primary":{"used_percent":7}');
});

test('his voice and the state of the folder are there before his first word, and a folder without a run stops nothing', () => {
  const page = text('skills', 'kiln', 'SKILL.md');
  const commands = [...page.matchAll(/^!`(.*)`$/gm)].map(([, command]) => command);
  assert.match(page, /^# The voice of Kiln$/m);
  // On Windows Claude Code refuses a line that reads outside the project, and the whole page with it.
  for (const command of commands) assert.doesNotMatch(command, /CLAUDE_PLUGIN_ROOT/);
  function greeting(cwd) {
    return commands.map(command => {
      const result = spawnSync('sh', ['-c', command], {
        cwd, encoding: 'utf8', env: { PATH: process.env.PATH, CLAUDE_PLUGIN_ROOT: root },
      });
      assert.equal(result.status, 0, command); // One failure keeps the skill from loading.
      return result.stdout;
    }).join('\n');
  }
  greeting(project({}));
  const stop = 'Stopped: by the person. Under way, maybe half done: counting';
  const tasks = Array.from({ length: 60 }, (_, i) => `- T${i + 1}: passed`).join('\n');
  const cwd = project({ 'status.md': `Step: build, open\nNext: check the count\n${tasks}\n${stop}\n` });
  assert.ok(greeting(cwd).includes(stop), 'a stop after a long task list reaches the greeting without Git');
  assert.equal(spawnSync('git', ['init', '-q'], { cwd }).status, 0);
  writeFileSync(join(cwd, 'tally'), 'zero\n');
  assert.equal(spawnSync('git', ['add', 'tally'], { cwd }).status, 0);
  writeFileSync(join(cwd, 'tally'), 'nine\n');
  const returned = greeting(cwd);
  assert.match(returned, /^Next: check the count$/m);
  assert.match(returned, /^AM tally$/m);
  assert.doesNotMatch(returned, /^\?\? \.kiln/m);
});
