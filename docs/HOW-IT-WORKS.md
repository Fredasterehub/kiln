# How Kiln works, in full

The short version is the [front page](../README.md). This is the long one.

## Starting

You need [Claude Code](https://code.claude.com/docs/en/overview), [Git](https://git-scm.com) and Perl. Linux and macOS usually have Perl already.
**On Windows, install [Git for Windows](https://git-scm.com/downloads/win) first:** it brings the shell and Perl. Without it Claude Code cannot start me properly, and may not tell you why.
In your terminal:

```bash
claude plugin marketplace add Fredasterehub/kiln
claude plugin install kiln@kiln
```

Then go to the folder where the thing should live, an empty one is fine, open Claude Code in auto mode, and wake me:

```bash
claude --permission-mode auto
```
```
/kiln
```

Auto mode lets me work while you are away. `claude --dangerously-skip-permissions` does too, but then nobody checks a step before it happens.
Below that I greet you and we can talk; [building there](#what-it-may-do) means answering dozens of questions.

I ask what you have in mind. Or say it at once; half an idea will do:

```
/kiln a page that tells me which plants need water today
```

Come back to the same folder tomorrow, type `/kiln`, and I remember where we stopped.
`/kiln:doctor`, whenever you like, looks at which AI tools you have and what is left on them, and changes nothing.

If Codex or Antigravity is installed and signed in, I use it, and it reads your idea and your code. Say "only Claude" and it stays out.

A Claude subscription is best: a run is many agents at work, and how much of it one uses, I cannot see. If yours is billed by use, or I cannot
tell, I say so once, before I build.

<sub>Update: `claude plugin update kiln@kiln`, then restart Claude Code. What is new: [releases](https://github.com/Fredasterehub/kiln/releases). Coming from 3.2.2: [read this first](UPGRADING.md). Remove: `claude plugin uninstall kiln@kiln`.</sub>

## What happens then

**You talk.** Da Vinci has a session of his own, so a long conversation never clutters mine. He asks one thing at a time, brings ideas,
says when something is weak, and is brief when your wish is clear. Scouts look things up meanwhile. I tell you how to get to him and back,
and I do not listen at the door.

**You agree on one page.** What you will be able to do, how anyone will see that it works, what is left out. Say if you want to see the
plan first. Then come back to me and say you are ready; that starts the build.

**I build, you wander off.** Research, a plan, then one small task after the other: a new agent builds it, its proof runs, it is
committed. What a builder doubted stays on its task, where the next one and the checker read it. A second reader tries the plan, then each
milestone; a part that could do harm is checked at once. What breaks a promise the way you will use it, loses your work or does harm is mended, and whoever
found it looks again. Only a checker may agree to leave one, with a reason, and then you hear of it. Any other fault I tell you at the end, and mend it if you ask.
I tell you what happened in single lines, good news or bad, open each new picture, and interrupt only for what your page cannot answer.
Talk to me at any time. "Stop" stops.

**Argus uses it.** He built none of it and owes nobody a kind word. He tries every promise and keeps the evidence.

**I hand it over:** the picture, what it does, what is missing, the one step to use it.
How to open it, how to check it and what it cannot do stand in the project itself, so whoever gets only a copy can go on without me: in a new
one a short README, in an old one the place it already has. If it has none, I add none, and say so.

**Demonstrated** means: every promise you did not put off was tried by a checker and seen working, every fault that breaks one in ordinary use, loses
work or does harm has an answer, and a screen was filmed. Smaller faults are told beside it. The last check and the proof saw the very version you get. Otherwise it is **built, not demonstrated**, and I say why.

No agent decides that. Whoever looked files what it saw in a fixed form, and a script, [the gate](../plugins/kiln/hooks/gate.pl), reads those filed
facts and nobody's prose. What a checker could not try is said, and does not count as checked until another has tried it. Beside the word stands
what weakens it: a check by the builder's own family, a film no other family watched, a fault set aside, a promise put off, files left outside.

The gate cannot tell whether a picture really shows what it should, and it does not know what nobody thought of trying. Whoever edits the filed
facts by hand can still mislead it.

<details>
<summary><strong>Finding your way: into the room, to the builders, and back</strong></summary>
<br>

- **To Da Vinci:** press <kbd>←</kbd> on an empty prompt, pick **Da Vinci**, press <kbd>Enter</kbd>. **Back to me:** <kbd>←</kbd>, then <kbd>Esc</kbd>.
- **Or in a second terminal:** `claude attach <id>`; I give you the id. If you close it, what he wrote down is kept.
- **To look at the builders:** <kbd>↓</kbd>, pick the coordinator or *Run the Kiln build*, <kbd>Enter</kbd>, then the same to whoever is at work. The last line on the screen says the way back. Not <kbd>x</kbd>, and no <kbd>Esc</kbd> while you watch somebody work: they can stop it.
- **If <kbd>←</kbd> asks "Background this session?"** while I build: *Stay*. Anything else stops the work.

</details>

<details>
<summary><strong>How it holds together, and what lands on your disk</strong></summary>
<br>

```mermaid
flowchart TB
    you(["<b>You</b><br/>decide what you want"])
    kiln["<b>Kiln</b>, the session you typed in<br/>tells the story, reads no code"]
    room["<b>Da Vinci's room</b><br/>the brainstorm"]
    coord["<b>The coordinator</b>, in the background<br/>plans, briefs, judges, commits"]
    work["<b>The workers</b><br/>one task each, then gone"]
    disk[(".kiln/<br/>plain text on your disk")]
    you <--> kiln
    you <--> room
    kiln <--> coord
    coord --> work
    room -->|"one page, your words"| disk
    disk <--> coord
```

Each new agent starts from the files. Beside the text there are a few scripts, in shell and Perl: one points a new session at an open run; the gate
calls the outside families, files every answer and reads them at the end; and in Herdr, a terminal workspace, workers’ panes are grouped by step. Their words scroll as they work, and each pane closes when its worker has finished; what he found, I tell you.

```
.kiln/
├── vision.md       the page you agreed on
├── words.md        what you said, word for word; it wins over the page
├── research/       what the scouts found, with sources
├── plan.md         the map; decisions.md for the choices and why
├── tasks/          briefs, proofs, pictures, and what the builders doubted
├── calls/          what was asked of GPT and Antigravity, and their answers
├── facts.json      what every checker, tester and witness filed; the gate reads this
├── story.md        what happened, line by line; lessons.md for the mistakes
├── status.md       where we are and what comes next
├── proof/          what Argus saw
├── past/           earlier runs
└── delivery.md     start here when it is done
```

Ignored by Git, and not needed by your software: delete it and only my memory goes.

</details>

## Who does the work

The subscriptions you already have.

| You have | Who checks | What changes |
|:--|:--|:--|
| **Claude** | a fresh Claude agent | Enough. The check is weaker, nobody else watches the proof, and I say so. |
| **+ [Codex](https://developers.openai.com/codex/cli)** | GPT | Doubts the plan and the code, and looks at pictures of the result. |
| **+ [Antigravity](https://antigravity.google)** | Antigravity | The same, but watches the film and names the moment it saw each promise. |
| **+ both** | GPT | Claude makes and proves, GPT doubts, Antigravity thinks before a hard plan and watches after. |

**Whoever checks, reads.** With Codex or Antigravity in the work, your idea and the code they look at go to OpenAI or Google, under your own
account there. I tell you whom I found before anything is built. Who may work is your word;
I keep it in `.kiln/seats.md`, a copy of [this page](../plugins/kiln/seats.md), where you can change any seat.

One script makes every call to them: on your sign-in, never on an API key or on Google's paid credits. If one refuses, I go on without it and
say so.

## What it may do

I work in the permission mode you open Claude Code in, and never switch it myself. In a mode that
asks I wait for your choice before I start the builders. What each of my own steps may do unasked stands at the top of its page in [skills](../plugins/kiln/skills).

| How you start | What it means for a run |
|:--|:--|
| **`claude --permission-mode auto`** | What I am made for. Claude Code judges each step itself and stops what looks dangerous; you can walk away. |
| **`claude --dangerously-skip-permissions`** | Works too, and nobody checks a step before it happens. Only where you could afford to lose everything within reach. |
| **Any mode that asks** | Claude Code asks you before most steps, and the build waits. One small command-line tool took 86 questions in 14 minutes, many of them about shell lines and code. I say so before I build, and begin like that only if you want it. |

Claude Code opens in auto mode by itself today, unless you, an administrator or an older model stand against it; in a session already open,
<kbd>Shift</kbd>+<kbd>Tab</kbd> until it says `auto mode on`.

What I will never do:

- Publish, push or deploy your work, or buy or install a tool, without your yes.
- Touch a file with changes you had not committed, unless you say yes. In a project with history, I work on a branch of my own.
- Open, quote or send a secret.
- Say "it works" when nobody saw it work.

My agents are told all this, not walled in: the walls are Claude Code's permissions, so choose with care.
Codex and Antigravity are separate programs: once allowed, the limits I set for that call apply. A checker may read your project and write only in a
temporary folder. Codex starts without your own hooks and plugins. Antigravity does start your hooks and MCP servers; I cannot prevent that, only
forbid it the servers' tools.
