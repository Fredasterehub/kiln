// Translate the kept answers in the test alone. Production takes typed answers from its caller.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const [kept, real] = process.argv.slice(2).map((path) => resolve(path));
const gate = fileURLToPath(new URL('../plugins/kiln/hooks/gate.sh', import.meta.url));
const work = mkdtempSync(join(tmpdir(), 'kiln-kept-'));
const read = (path) => readFileSync(path, 'utf8');
const clean = { found: [], tried: [] };
const bin = join(work, 'bin');
mkdirSync(bin);
writeFileSync(join(bin, 'agy'), `#!/usr/bin/env bash
printf '{"event":"init","init":{"model":"gemini-test"}}\\n'
printf '{"event":"result","result":{"status":"SUCCESS","response":"Kept fixture","structured_output":%s}}\\n' "$(cat .kiln/draft.json)"
`, { mode: 0o755 });

function replay(name, old, screen, use) {
  const dir = join(work, name);
  const kiln = join(dir, '.kiln');
  const original = join(old, '.kiln');
  mkdirSync(join(kiln, 'calls'), { recursive: true });
  writeFileSync(join(kiln, 'crew.md'), 'Crew: claude gpt antigravity\n');
  writeFileSync(join(kiln, 'vision.md'), 'Show: ' + (screen ? 'screen' : 'command') + '\n' +
    read(join(original, 'vision.md')).replace(/^Show:.*\n/m, ''));
  const source = join(dir, 'product');
  writeFileSync(source, 'This path represents the archived version.\n');
  const env = { ...process.env, GIT_CEILING_DIRECTORIES: work, PATH: bin + ':' + process.env.PATH };
  delete env.CLAUDE_PROJECT_DIR;
  function run(args, failure) {
    const result = spawnSync('bash', [gate, ...args], { cwd: dir, env, encoding: 'utf8' });
    const diagnostic = result.stdout + result.stderr;
    if (failure) {
      assert.equal(result.status, 1, diagnostic);
      assert.match(diagnostic, failure);
    } else {
      assert.equal(result.status, 0, diagnostic);
    }
    return result.stdout;
  }
  function file(job, answer, failure, family = 'claude') {
    writeFileSync(join(kiln, 'draft.json'), JSON.stringify(answer));
    if (family === 'antigravity') {
      writeFileSync(join(kiln, 'calls', job + '.brief.md'), 'Recorded observations from an archived fixture.');
      return run(['call', job, family, 'gemini-test', 'medium', 'read-only', job], failure);
    }
    return run(['file', job, '.kiln/draft.json'], failure);
  }
  function review(job, answer, findings = [], failure) {
    run(['open', job, 'checker', 'claude', 'product', ...findings]);
    file(job, { ran: 'As kept in the archive.', ...answer, untried: [] }, failure);
  }
  function prove(answer, { omit, failure } = {}) {
    run(['open', 'proof', 'prover', 'claude']);
    const proof = join(original, 'proof');
    const files = readdirSync(proof);
    const extension = screen ? '.png' : '.txt';
    for (const result of answer.outcomes) {
      const id = result.promise;
      if (id === omit || result.result !== 'shown') continue;
      const capture = files.find((file) => file === id + extension ||
        (file.startsWith(id + '-') && file.endsWith(extension) && result.observation.includes(file)));
      assert.ok(capture, name + ' has no named capture for ' + id);
      copyFileSync(join(proof, capture), join(kiln, 'proof', id + extension));
    }
    if (files.includes('film.mp4')) copyFileSync(join(proof, 'film.mp4'), join(kiln, 'proof', 'film.mp4'));
    file('proof', answer, failure);
  }
  run(['release', 'product']);
  use({ original, source, run, file, review, prove,
    facts: () => JSON.parse(read(join(kiln, 'facts.json'))),
    verdict: (pattern) => assert.match(run([]), pattern, name) });
  console.log('Replayed ' + name);
}
function report(text) {
  const outcomes = [...text.matchAll(/^\s*`?(P\d+)[: ]+\s*(shown|failed|not shown)\b[,: -]*([^\n]*)/gm)]
    .map(([, promise, result, observation]) => ({ promise, result: result.replace(' ', '_'), observation: observation || 'See the session.' }));
  assert.ok(outcomes.length, 'Archived report contains no outcomes.');
  return { outcomes, directions: text.match(/^Drive:\s*(.+)$/m)?.[1] || 'Use the retained proof directions.' };
}
function findings(text) {
  return [...text.matchAll(/^(?:Found [^:\n]+:|Finding [^:\n]+:|must fix:)\s*(.+)/gm)]
    .map(([, observation]) => {
      const cases = [...observation.matchAll(/`([^\n`]+)`/g)]
        .map((match) => match[1]).filter((command) => /^(?:sh|python|add|list|total)\b/.test(command));
      const promise = observation.match(/\bP\d+\b/)?.[0];
      return { kind: promise ? 'promise' : 'harm', target: promise || 'Incorrect product behavior', cases: cases.length ? cases : [observation], observation };
    });
}
function keptAnswer(original, file) {
  const text = read(join(original, file));
  const call = text.match(/^Call ([A-Za-z0-9_-]+)$/m)?.[1];
  if (!call) return text;
  const base = join(original, 'calls', call);
  if (existsSync(base + '.md')) return read(base + '.md');
  const events = read(base + '.jsonl').trim().split('\n').map(JSON.parse);
  return events.at(-1).result.response;
}

try {
  for (const name of ['asis', 'anyfile', 'emptyreview', 'noreview', 'nowitness', 'oldchecked', 'oldproof', 'reportfailed', 'samefam', 'looked']) {
    replay(name, join(kept, name), true, ({ original, source, file, review, run, prove, verdict }) => {
      const answer = report(read(join(original, 'proof/report.md')));
      if (name === 'anyfile') {
        prove(answer, { omit: 'P1', failure: /proof\/P1.png/ });
        return verdict(/prover left no accepted report/);
      }
      if (name === 'oldchecked') {
        review('before', clean);
        writeFileSync(source, 'Product repaired since the earlier look.');
      }
      prove(answer);
      if (name === 'oldproof') {
        writeFileSync(source, 'Product moved since its proof.');
        return verdict(/prover used a different product version/);
      }
      if (name === 'looked' || name === 'reportfailed') {
        assert.ok(answer.outcomes.some((result) => result.result === 'failed'));
        return verdict(name === 'looked' ? /P1 failed/ : /P4 failed/);
      }
      if (name === 'asis' || name === 'emptyreview' || name === 'noreview') {
        if (name === 'emptyreview') {
          run(['open', 'blank', 'checker', 'claude', 'product']);
          file('blank', {}, /missing found/);
        }
        return verdict(/checker left no accepted review/);
      }
      if (name === 'oldchecked') return verdict(/checker read a different product version/);
      review('check', clean);
      if (name === 'nowitness') return verdict(/No other family watched/);
      run(['no-witness', 'Only the builder family could look.']);
      verdict(/demonstrated[^]*builder's own family/);
    });
  }

  replay('plainfinding', join(kept, 'plainfinding'), false, ({ original, review, prove, verdict }) => {
    const observed = findings(read(join(original, 'tasks/M1-review.md')));
    assert.ok(observed.length);
    review('check', { found: observed, tried: [] });
    prove(report(read(join(original, 'proof/report.md'))));
    verdict(/finding check-1 still needs an answer/);
  });

  for (const name of ['true', 'typed', 'unlisted']) {
    replay(name, join(kept, name), false, ({ original, source, review, prove, verdict }) => {
      const answer = report(read(join(original, 'proof/report.md')));
      if (name === 'typed') {
        prove(answer);
        return verdict(/checker left no accepted review/);
      }
      if (name === 'unlisted') {
        return review('check', { found: [{ kind: 'promise', target: 'P3', cases: ['Kept case'], observation: 'The promised result is absent.' }], tried: [] }, [], /does not list P3/);
      }
      const observed = findings(read(join(original, 'calls/M1-review.md')));
      for (const [number, look] of [[8, 'M1-look.md'], [9, 'M1-look-6.md']]) {
        const detail = read(join(original, 'tasks', look)).match(new RegExp('^' + number + '\\. (?:open|closed)[:,]?\\s*(.+)$', 'm'))?.[1];
        assert.ok(detail, 'The kept finding ' + number + ' is present.');
        observed.push(...findings('Found retained: ' + detail));
      }
      review('before', { found: observed, tried: [] });
      writeFileSync(source, 'Kept repair.');
      const finalLook = read(join(original, 'tasks/M1-look-7.md'));
      const aside = finalLook.match(/^8\. accepted: (.+)$/m)?.[1];
      assert.ok(aside);
      const tried = observed.map((finding, i) => i === 7
        ? { finding: 'before-8', result: 'set_aside', cases: [], reason: aside }
        : { finding: 'before-' + (i + 1), result: 'retried',
          cases: finding.cases.map(() => 'held'), reason: 'The retained final retry held.' });
      review('retold', { found: [], tried }, tried.map((finding) => finding.finding));
      prove(answer);
      verdict(/^demonstrated/);
    });
  }

  for (const [lap, reviewers, provers] of [
    ['', ['c-clean', 'c-clean2', 'c-de', 'c-one', 'c-two', 'c-solo', 'o-check', 'x-check'],
      ['c-clean', 'c-de', 'c-one', 'c-solo', 'n-prove3', 'o-prove1', 'o-prove2', 'x-prove']],
    ['second', ['ca-clean', 'cg-one', 'ch-clean', 'ch-two', 'cl-two', 'co-one', 'cs-de'],
      ['pa-de', 'ph-clean', 'ph-two', 'pl-clean', 'po-one', 'ps-de']],
  ]) {
    for (const name of [...new Set([...reviewers, ...provers])]) {
      const old = join(real, lap, 'runs', name);
      replay('real-' + lap + '-' + name, old, false, ({ original, review, prove }) => {
        if (reviewers.includes(name)) {
          const candidates = ['draft-review.md', 'reviews.md', 'tasks/M1-review.md'];
          const page = candidates.find((file) => existsSync(join(original, file)));
          assert.ok(page, name + ' has no review');
          review('check', { found: findings(keptAnswer(original, page)), tried: [] });
        }
        if (provers.includes(name)) {
          const page = existsSync(join(original, 'draft-report.md')) ? 'draft-report.md' : 'proof/report.md';
          const answer = report(keptAnswer(original, page));
          const missing = answer.outcomes.find(({ promise, result }) => result === 'shown' && !existsSync(join(original, 'proof', promise + '.txt')));
          if (missing) {
            prove(answer, { omit: missing.promise, failure: /is missing or empty/ });
          } else {
            prove(answer);
          }
        }
      });
    }
  }

  for (const [name, closed] of [['s-good', 3], ['s-aside', 2], ['s-bad', 1]]) {
    replay('real-' + name, join(real, 'runs', name), false, ({ original, review, source, facts }) => {
      const words = read(join(original, 'reviews.md'));
      const earlier = [...words.matchAll(/^Found ([^:]+): (.+)$/gm)];
      const found = findings(words);
      assert.equal(earlier.length, found.length);
      review('first', { found, tried: [] });
      writeFileSync(source, 'Kept repair for ' + name);
      const seen = new Map([...words.matchAll(/^Retried ([^:]+): (.+)$/gm)].map(([, id, reason]) => [id, reason]));
      const tried = earlier.map(([, id], i) => ({
        finding: 'first-' + (i + 1), result: 'retried',
        cases: found[i].cases.map(() => seen.has(id) ? 'held' : 'not_tried'),
        reason: seen.get(id) || 'The archived second look did not report that this finding held.',
      }));
      review('second', { found: [], tried }, tried.map((result) => result.finding));
      const settled = facts().answers.at(-1).answer.tried.filter(({ result, cases }) => result === 'set_aside' || cases.every((one) => one === 'held'));
      assert.equal(settled.length, closed);
    });
  }

  for (const name of ['w-agy', 'w-luna']) {
    const old = join(real, 'second/runs', name);
    replay('real-second-' + name, old, true, ({ original, review, prove, file, run, verdict }) => {
      review('check', clean);
      prove(report(keptAnswer(original, 'proof/report.md')));
      const outcome = [...keptAnswer(original, 'draft-witness.md').matchAll(/^(P\d+)\s+(\d+:[0-5]\d|unseen)\s+(.+)/gm)]
        .map(([, promise, moment, observation]) => ({ promise, moment, observation }));
      assert.equal(outcome.length, 3);
      run(['open', 'watch', 'witness', 'antigravity']);
      file('watch', { outcomes: outcome }, null, 'antigravity');
      verdict(outcome.some(({ moment }) => moment === 'unseen') ? /witness did not see/ : /^demonstrated/);
    });
  }
} finally {
  rmSync(work, { recursive: true, force: true });
}
