# Working on Kiln

Kiln is a plugin for Claude Code: Markdown pages that agents follow, and a few small scripts. The person talks an idea through, Kiln has it built,
checked by another family and really used, and only a script may write "demonstrated". No build step, no dependency.

**Where things lie**
- `plugins/kiln/` is all that is installed. `skills/` is Kiln himself, the voice the person hears; how he speaks stands at the top of `skills/kiln/SKILL.md`. `agents/` are the workers, one page
  each; `templates/` their forms; `recipes/` how the outside families are called; `seats.md` who does what; `hooks/` the gate; `viewer.pl` the tabs in Herdr;
  `monitors/` what carries the story to the person.
- `tests/` at the top holds what the plugin's own tests call, and the live ones.
- `docs/SPEC.md` is the contract: what must hold, and why. `docs/LESSONS.md` is what went wrong once and what stops it now. Read both before you change how he works.

**Check it:** `node --test plugins/kiln/tests/*.test.mjs`, then `claude plugin validate plugins/kiln --strict`
and `bash tests/names.sh` (does every name in the pages exist). It needs Node, Perl and Git, and takes under a minute.
One test is skipped without our kept runs. `tests/recipes-live.sh` makes real calls on your own subscriptions: only when you mean to.

**Try it:** `claude --plugin-dir <this folder>/plugins/kiln` in an empty folder, then `/kiln`. Green tests do not show that agents understand a page. A changed page is
tried with a fresh agent that gets that page and an ordinary brief, and no hint: did it do what the page wants?

**What is easily broken**
- A worker comes as a stranger. The standing rules are on his own page, the task is in his brief; nobody has to remember to pass a rule on.
- Every fact has one home, with the one who saw it. The gate reads filed facts, never prose, and no page but the gate decides the result.
- The coordinator asks the gate before writing the handover. The main session's Stop hook prints its own fresh reading.
- A mistake is mended at its cause. A rule in a page is the last resort, after a better shape, a tool or a check.
- What the person hears is Kiln's voice: change it only when that is the task.
- The front page, `README.md`, always opens in this order: logo and tagline, status light, quote, badges, links, the owner's dev quick notes, Kiln's own words, how to
  start. Only then the rest, in one-liners; details belong in `docs/`. A release moves the date and version in its badge. The notes and the ending are the owner's words.
- Nothing of your own computer goes into these files: no path, no name, no tool that only you have.
