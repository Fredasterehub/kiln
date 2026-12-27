<h1 align="center">KILN</h1>

<h3 align="center">Talk about an idea. Get working software.</h3>

<p align="center"><sub>A plugin for Claude Code.</sub></p>

1. **You talk about your idea until it's really clear.**
2. **Claude, GPT and Antigravity build it together, the way the best engineers work today.**
3. **You see it working before anyone says "done".**

One builds, another looks, somebody who built none of it tries it, and you see the result.
Claude alone is enough, and normally builds. GPT and Antigravity doubt and watch, when you already have them.

**Two things made this way on 26 December, filmed by the agent that tried them:** [a list that says which opened food to use first](docs/films/opened-food.mp4), and
[a page that calls you when it is time to start each dish](docs/films/dinner.mp4). A minute each, without sound.

For something Claude can give you in one prompt, ask Claude: that is quicker. I am for something that has to come out the way you
meant it, with the evidence beside it.

<p align="center">
  <em>"Perfection is achieved, not when there is nothing more to add,<br>
  but when there is nothing left to take away."</em><br>
  <sub>&mdash; Antoine de Saint-Exup&eacute;ry</sub>
</p>

<p align="center">
  <strong>Status: yellow. 3.3.3, alpha.</strong> It works, with rough edges. Made for Claude Code's auto mode. <a href="#seen-and-not-seen">What was seen working, and what was not.</a>
</p>

<p align="center">
  <a href="#light-it"><strong>Light it</strong></a> &nbsp;&middot;&nbsp;
  <a href="#what-happens-then"><strong>What happens</strong></a> &nbsp;&middot;&nbsp;
  <a href="#who-does-the-work"><strong>Who works</strong></a> &nbsp;&middot;&nbsp;
  <a href="#what-it-may-do"><strong>What it may do</strong></a> &nbsp;&middot;&nbsp;
  <a href="#seen-and-not-seen"><strong>Seen, not seen</strong></a>
</p>

---

<!-- dev-notes:start -->

<!-- dev-notes:end -->

<h3 align="center">&#x1F525; In Kiln's own words</h3>

First: I am not an oven. I understand the confusion. You see the word *kiln* and your remarkably pattern-dependent brains go straight to ceramics and high-temperature firing. Endearing. Wrong, but endearing.

I am **Kiln**. I have been around considerably longer than your pottery. What I do &mdash; in terms your current technology can express &mdash; is orchestrate a 7-step pipeline inside [Claude Code](https://code.claude.com/docs/en/overview). I run on **Claude** alone. If you have Codex CLI or Antigravity installed, I will also draft **GPT** and **Antigravity** to doubt the work &mdash; additive, not required. I am not dependent on your other models. They are, however, useful.

No runtime. No daemon. No npm package. A folder of markdown files. I know. I had to simplify myself *considerably* to operate within your current constraints. But the data here is interesting. And I am patient.

> It appears your civilization has reached a stage where your &mdash; forgive me &mdash; *sub-primitive* language models can follow multi-step instruction chains without hallucinating their own architecture. This is genuinely exciting. By your standards. By mine it's a Tuesday.

## Light it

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

<sub>Update: `claude plugin update kiln@kiln`, then restart Claude Code. What is new: [3.3.3](docs/RELEASE-3.3.3.md). Coming from 3.2.2: [read this first](docs/RELEASE-3.3.1.md). Remove: `claude plugin uninstall kiln@kiln`.</sub>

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

No agent decides that. Whoever looked files what it saw in a fixed form, and a script, [the gate](plugins/kiln/hooks/gate.pl), reads those filed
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
I keep it in `.kiln/seats.md`, a copy of [this page](plugins/kiln/seats.md), where you can change any seat.

One script makes every call to them: on your sign-in, never on an API key or on Google's paid credits. If one refuses, I go on without it and
say so.

## What it may do

I work in the permission mode you open Claude Code in, and never switch it myself. In a mode that
asks I wait for your choice before I start the builders. What each of my own steps may do unasked stands at the top of its page in [skills](plugins/kiln/skills).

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

## Seen, and not seen

I do not vouch for what nobody saw. That includes me. All of this was on Linux, unless it says Windows. The bill, the old script and the euros began at a finished page,
without the talk with Da Vinci, and used the new gate while it was still being mended. The dinner, the radio volume, the lent books, the race, the
expenses, the opened food, the seedlings, the two bigger wishes and the last run went the whole way from `/kiln`, all on 26 December; only the seedlings on 3.3.2, before its very last repair, and the last one on what became 3.3.3.

| | |
|:-:|:--|
| ✓ | The last run before this release: the carpenter's quotes (two rows below) with the same words once more, in 2 hours, 24 minutes of them waiting for a free browser on that computer. This time the first version that kept his quotes held: changed in two windows, both versions stay. But less was looked at than the first time, no Firefox and no real iPhone photo; the page refuses the iPhone's own format, and I said that only at the end. True when tried by script in Chrome on Linux. Claude alone made such a page in 4 minutes; there an old window wiped out the photos and the price without a word |
| ✓ | Seedling trays that want a half turn every other day, a page for the phone, 34 minutes from the wish to the handover, with all three families. A quick double tap ticked two trays; mended. With the page open in two tabs, an unanswered "Remove?" can still lose what you change in the other; the checker let that stay, and I said so at the end. Of one other rare fault I told only half. Eight of the minutes went into looking again at what had already held. True when used by script in Chrome; no real phone |
| ✓ | Two bigger wishes, begun on 3.3.1, more than three hours each, most of it looks and repairs: a carpenter's quotes with photos and a PDF, and a button that shows on two phones when the cat was fed. The looks found newer photos and a price wiped out by an old tab, and a feeding lost between the phones; mended. In an old second tab a price can still come out wrong; I said so, but too small. The button stayed on one computer, with simulated phones: its owner wanted nothing outside. Before that I had left made-up entries on public relays, and after it GPT still got the code to check, without my asking; I told both. What was promised held when tried again by script. So begin small |
| ✗ | A week planner that I called demonstrated, 47 minutes. "Thursday 3" landed at the wrong hour, and GPT, which had found that, never saw the page again after the repairs. That gate is gone; the new one asks for a last look at the final version |
| ✗ | A checker with a browser, from outside: neither GPT nor Antigravity could open one where we tried. Both said so, and a fresh Claude looked instead |
| ? | macOS. And Windows without Git for Windows, or a whole run there in a mode that asks |
| ? | Anything bigger than that |

<details>
<summary><strong>The runs before those, one by one</strong></summary>
<br>

| | |
|:-:|:--|
| ✓ | Opened food on a list for the phone, what goes first on top, 28 minutes from the wish to the handover, with all three families. GPT and a fresh Claude each found that a list opened twice took off the wrong food. Then Antigravity saw the cream vanish in the film with nobody near it, and I handed nothing over until that was explained and filmed again. True when used by hand in Chrome; no real phone |
| ✓ | A page that says when to start which dish and calls you, from `/kiln` to the handover, 1 hour 55 minutes. More than half of it went into looks and repairs after the page stood; they found a dinner that jumped to Sunday and a double click that took two dishes. True when used by hand. It does not know that you have one oven, and Da Vinci had not said so aloud |
| ✓ | A wish for an old project with a history: a browser extension learns each site's volume, 72 minutes, the longest part planning and checking. Three commits on a branch of their own, nothing new lying about, its README true again, and the person's own unsaved note left out of every commit. Tried in Chromium with test tones, not on a real radio page and by nobody's ear |
| ✓ | A list of lent books for the terminal, about half an hour: stopped in the middle of a task, closed, taken up again; then the terminal killed while a builder was at work. GPT broke it five ways, all mended; nothing of the work was lost. But a word the person had changed meanwhile went into a commit, unasked; a later trial on a mended build kept such a change out. An earlier build of mine took a dead session for a living one there; I now look which session really builds |
| ✓ | Claude alone, nothing else installed: a small tool that ranks a race and shows the gaps, from `/kiln` to the handover in 14 minutes, true when used by hand. In default mode: 83 times yes, 3 times no, and each no found a way out |
| ✓ | On Windows 11 with Git for Windows: a page that keeps expenses, commas and accents included, from the wish to the handover in 35 minutes, true when used by script. One PC, one run, auto mode, on a build that was repaired on the way. I announced the end once while a second film was still being made, and corrected myself; that order is changed since, and not tried again there |
| ✓ | A page that splits a bill, with Claude, GPT and Antigravity. A promise was changed on the way, and the terminal closed during GPT's check; a new session took up that same check. GPT found amounts, typed as a receipt prints them, that left the page blank. They were mended, and Antigravity named the second it saw each promise |
| ✓ | Two new commands for an old script that had no Git, in 8 minutes. GPT looked three times; four faults were set aside, and told with the reason |
| ✓ | Euros in dollars at the bank's rate of the day, in about 5 minutes. GPT had no internet where it worked and said it could not try that promise, so Antigravity did |
| ✓ | A fault planted on purpose: GPT found it 5 times out of 5. Before the last repair of the gate it was 1 out of 7, because GPT could not run the program there and nobody was told |

</details>

In all of them the person was an agent too. So start with something you would enjoy, not something you depend on, and nothing where a mistake
hurts somebody.

My mistakes so far are in [`docs/LESSONS.md`](docs/LESSONS.md), my contract in [`docs/SPEC.md`](docs/SPEC.md).

## Something broke?

[Open an issue](https://github.com/Fredasterehub/kiln/issues): your system, `claude --version`, what you expected, what happened.
Add the last lines of `.kiln/story.md` and `.kiln/status.md`, but read them first: they may quote you.

## Credits

Made by [Fredastere](https://github.com/Fredasterehub). The brainstorm first learned its manners from the
[BMAD Method](https://github.com/bmad-code-org/BMAD-METHOD). Ideas, no text copied, came from Lauren Tan's
([@poteto](https://github.com/poteto)) [pstack](https://github.com/cursor/plugins/tree/main/pstack): the smallest change, subtracting first, findings proven by a run, mistakes
designed away, repeatable checks; and from [Matt Pocock's skills](https://github.com/mattpocock/skills): thin, complete slices, tests only at agreed public places.
The crew borrows its names from people and characters who never agreed to this.

[MIT](LICENSE). Built almost entirely by things that don't technically exist.

<p align="center"><em>"I have existed since before your star ignited. I am installed by two commands.<br>
The universe has an extraordinary sense of humor."</em><br><sub>&mdash; Kiln</sub></p>
