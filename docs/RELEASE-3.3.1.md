# Kiln 3.3.1

I was rewritten as text. Still not an oven. If you know 3.2.2, this is what you will notice:

- **`/kiln:fire` is now `/kiln`.** Type it alone and I greet you; type a wish behind it and we begin. `/kiln:doctor` keeps its name.
- **Made for auto mode.** Open Claude Code with `claude --permission-mode auto`; `claude --dangerously-skip-permissions` works too, but then nobody checks a step before it happens. In a mode that asks I say so before I build, and begin only if you want it like that.
- **No interview at the door.** The presets are gone. You talk with Da Vinci, in a session of his own, until one page says what you will be able to do.
- **It is built behind your back.** A coordinator works in the background; I tell you what happened in single lines, open each new picture, and you can talk to me meanwhile.
- **Used, not only tested.** An agent that built nothing tries every promise and keeps the evidence, for a screen a film. Whoever looked files what it saw in a fixed form; a script reads those facts, never prose, and the run ends as `demonstrated` or as `built, not demonstrated`, with the reason. What nobody could try does not count as checked.
- **Claude normally builds now, and GPT checks.** Antigravity can join and watch the film. Claude alone is still enough. To change a seat, tell me.
- **Node is no longer needed.** I am Markdown and a few scripts: hooks at the start and the end of a session, the gate, which also calls GPT and Antigravity, and a viewer for Herdr. They need a shell and Perl; on Windows, install Git for Windows first, it brings both.
- **The project explains itself.** How to open and check it, and what it cannot do, stand with the product, in a new project in a short README. `.kiln/` is only my memory.
- **Gone, with nothing one for one in their place:** the plan locked by a digest, the scripted dependency scan, protected paths, a branch and a tag for each milestone. In a project with history I work on one branch, `kiln/<name>`.

## Coming from 3.2.2

- **Finish an open run first.** I cannot continue one from 3.2.2. A window that is already open keeps 3.2.2 until you restart it.
- **Update:** `claude plugin update kiln@kiln` in your terminal, then restart Claude Code. If it says 3.2.2 is the latest, run
  `claude plugin marketplace update kiln` first.
- **Your old `.kiln/` folder:** I tell you what I found and ask. With your yes I set it aside unchanged in `.kiln-old/` (or `-2`, `-3`, if that is
  taken; I tell you which). What Git had, it keeps with your next full commit, usually shown as moved. Files Git had not known no longer show in
  `git status` there, and `git clean -X` would remove them. With a no I touch nothing.
- **Back to 3.2.2:**
  ```bash
  claude plugin marketplace remove kiln
  claude plugin marketplace add 'Fredasterehub/kiln#v3.2.2'
  claude plugin install kiln@kiln
  ```
  To take up the old run again, in the project: first `mv .kiln .kiln-new` (any name that is still free), then `mv .kiln-old/.kiln .` with the exact
  folder I named to you (`git mv` if Git had it).

Alpha. On Windows one whole run went through, with Git for Windows, on a build shortly before this one. macOS is untried. What was seen working, and what was not, stands in the [README](https://github.com/Fredasterehub/kiln/blob/v3.3.1/README.md#seen-and-not-seen).
