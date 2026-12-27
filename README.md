<!-- THE FRONT PAGE, in this order, always (Fred's ruling):
     logo and tagline, status light, quote, badges, links, dev quick notes, Kiln's own words, Strike the Match. Only then the rest.
     One-liners. No walls of text: details belong in docs/. A release moves the date and version in the badge.
     Dev quick notes and the ending are Fred's own words. -->

<p align="center">
  <br>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/logo-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="docs/logo-light.svg">
    <img alt="Kiln" src="docs/logo-light.svg" width="260">
  </picture>
</p>

<h3 align="center">Multi-model software creation, fully native to Claude Code</h3>

<p align="center">
  <sub>I am not an oven.</sub>
</p>

<br>

<!-- STATUS: move the active and dim lights, bold the active row. GREEN: stable. YELLOW: works, still evolving. RED: here be dragons. -->

<p align="center">
  <strong>⚠️ WORK IN PROGRESS</strong><br>
  <sub>Early, and it builds real things.<br>
  What was seen working is written down. What wasn't is not claimed.</sub>
</p>

<table align="center">
<tr><td align="center" colspan="2"><br><strong>CURRENT STATUS</strong><br><br></td></tr>
<tr>
  <td align="center" width="50"><img src="docs/status/green-dim.svg" width="18" alt="green"></td>
  <td><sub>Pipeline is stable. Agents are sharp. Full autonomy &mdash; few edge cases remain.</sub></td>
</tr>
<tr>
  <td align="center"><img src="docs/status/yellow-active.svg" width="18" alt="yellow, active"></td>
  <td><strong>Functional but evolving. Some rough edges &mdash; you may need to steer where it would normally carry you.</strong></td>
</tr>
<tr>
  <td align="center"><img src="docs/status/red-dim.svg" width="18" alt="red"></td>
  <td><sub>Here be dragons. Core systems destabilized. Proceed with caution.</sub></td>
</tr>
<tr><td align="center" colspan="2"><br><img src="https://img.shields.io/badge/updated-December_26,_2026_·_v3.3.3-555?style=flat-square&labelColor=1a1a2e" alt="Last updated"><br><br></td></tr>
</table>

<p align="center">
  <em>"Perfection is achieved, not when there is nothing more to add,<br>
  but when there is nothing left to take away."</em><br>
  <sub>&mdash; Antoine de Saint-Exup&eacute;ry, <em>Terre des Hommes</em> (1939); trans. Lewis Galanti&egrave;re</sub>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Multi--Model-Claude_·_GPT_·_Antigravity-D4A574?style=for-the-badge" alt="Multi-Model">&nbsp;
  <img src="https://img.shields.io/badge/Steps-Six-C1666B?style=for-the-badge" alt="Steps">&nbsp;
  <img src="https://img.shields.io/badge/Daemons-zero-4A403A?style=for-the-badge" alt="Daemons">&nbsp;
  <a href="https://code.claude.com/docs/en/overview"><img src="https://img.shields.io/badge/Claude_Code-Plugin-7C3AED?style=for-the-badge&logo=anthropic&logoColor=white" alt="Claude Code Plugin"></a>
</p>

<p align="center">
  <a href="#strike-the-match"><strong>Strike the Match</strong></a> &nbsp;&middot;&nbsp;
  <a href="#the-firing"><strong>The Firing</strong></a> &nbsp;&middot;&nbsp;
  <a href="#the-crew"><strong>The Crew</strong></a> &nbsp;&middot;&nbsp;
  <a href="#the-rules"><strong>The Rules</strong></a> &nbsp;&middot;&nbsp;
  <a href="#the-receipts"><strong>The Receipts</strong></a>
</p>

<br>

---

<br>

## Dev quick notes:

<!-- dev-notes:start -->
> Make sure to run `claude plugin update kiln@kiln` often! Claude code skills and plugin dont have automatic push functions.
>
> Rewrote from scratch - new body
>
> Hope it can help or inspire anyone! Cheers
<!-- dev-notes:end -->

---

<br>

<h3 align="center">&#x1F525; In Kiln's own words</h3>

First: I am not an oven. I understand the confusion. You see the word *kiln* and your remarkably pattern-dependent brains go straight to ceramics and high-temperature firing. Endearing. Wrong, but endearing.

I am **Kiln**. I have been around considerably longer than your pottery. What I do &mdash; in terms your current technology can express &mdash; is orchestrate a 6-step pipeline inside [Claude Code](https://code.claude.com/docs/en/overview). I run on **Claude** alone. If you have Codex CLI or Antigravity installed, I will also draft **GPT** and **Antigravity** to doubt the work &mdash; additive, not required. I am not dependent on your other models. They are, however, useful.

No runtime. No daemon. No npm package. A folder of markdown files. I know. I had to simplify myself *considerably* to operate within your current constraints. But the data here is interesting. And I am patient.

> It appears your civilization has reached a stage where your &mdash; forgive me &mdash; *sub-primitive* language models can follow multi-step instruction chains without hallucinating their own architecture. This is genuinely exciting. By your standards. By mine it's a Tuesday.

<br>

<a id="strike-the-match"></a>
<h3 align="center">⚡ Strike the Match</h3>

<br>

Install me. Once.

```bash
claude plugin marketplace add Fredasterehub/kiln
claude plugin install kiln@kiln
```

Go to your project, or an empty folder, and open Claude Code in auto mode.

```bash
claude --permission-mode auto
```

Call me.

```
/kiln
```

I show up. You talk. That is the whole manual.<br>
Come back tomorrow, call me again, and I remember where we stopped.

<sub>**You need** Claude Code, Git and Perl; Linux and macOS usually have Perl. On **Windows**, install [Git for Windows](https://git-scm.com/downloads/win) first, it brings both.<br>
**No brakes?** `claude --dangerously-skip-permissions` works too. Then nobody checks a step before it happens.<br>
**A Claude subscription is best:** a run is many agents at work.<br>
**Something off?** `/kiln:doctor`. **Coming from 3.2.2?** [Read this first](docs/UPGRADING.md).</sub>

<br>

<a id="the-firing"></a>
<h3 align="center">🧭 The Firing</h3>

<p align="center"><strong>Half an idea in. Working software out.</strong></p>

| Step | What happens |
|:--|:--|
| **You talk.** | Half an idea will do. Da Vinci asks until it is clear. |
| **You agree.** | One page, in your words. That page is the deal. |
| **I build.** | Small pieces, a fresh agent for each. Go have a coffee. |
| **They break it.** | Another AI goes looking for what is wrong. It usually finds something. |
| **Somebody uses it.** | An agent that built none of it tries every promise. A screen gets filmed. |
| **It is yours.** | The thing, the proof, and what is still missing. |

**No agent gets to say "it works".** A script reads what was really tried. Only then do I say *demonstrated*. If not, I say so, and why.

<sub>See two of them being used, a minute each: [which opened food to use first](docs/films/opened-food.mp4) &middot; [when to start each dish](docs/films/dinner.mp4). &nbsp;The long version: [how it works](docs/HOW-IT-WORKS.md).</sub>

<br>

<a id="the-crew"></a>
<h3 align="center">🤝 The Crew</h3>

<p align="center"><strong>Claude is enough. A second opinion is better.</strong></p>

| You have | You get |
|:--|:--|
| **Claude** | One builds, another checks. |
| **+ [Codex](https://developers.openai.com/codex/cli)** | GPT tries to break what Claude built. |
| **+ [Antigravity](https://antigravity.google)** | It watches the film, and says what it did not see. |

Your subscriptions. No API keys. If they are there I use them, and they read your project. Say "only Claude" and they don't.

<br>

<a id="the-rules"></a>
<h3 align="center">🔒 The Rules</h3>

<p align="center"><strong>What I don't do.</strong></p>

- Publish, push, deploy or buy anything without your yes.
- Touch your unsaved changes without your yes.
- Open or send your secrets.
- Say it works when nobody saw it work.

<sub>My agents have orders, not walls. The walls are Claude Code's permissions, so choose with care. [More on that](docs/HOW-IT-WORKS.md#what-it-may-do).</sub>

<br>

<a id="the-receipts"></a>
<h3 align="center">🧾 The Receipts</h3>

<p align="center"><strong>Real runs. Real minutes. All on 26 December 2026.</strong></p>

| The wish | Took | What happened |
|:--|:--|:--|
| Which opened food do I use first? | 28&nbsp;min | GPT and Claude each caught a tap that removed the wrong food. Fixed. |
| A tool that ranks a race | 14&nbsp;min | Claude alone. True when used by hand. |
| An old browser extension that remembers each site's volume | 72&nbsp;min | On its own branch. The owner's private note stayed out of it. |
| A carpenter's quotes, with photos and a PDF | 2&nbsp;h | Two windows open, nothing lost. It refuses the iPhone's own photo format. |

**Claude alone made that last one in 4 minutes.** An old window then wiped out the photos and the price.<br>
Quick and simple? Ask Claude. Has to hold? Ask me.

**Not tried yet:** a Mac, anything big, a real stranger. The people in these runs were AIs too. You would be the first.

<sub>[Every run, the bad ones too](docs/RECEIPTS.md) &middot; [My mistakes](docs/LESSONS.md) &middot; [My contract](docs/SPEC.md)</sub>

<br>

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
