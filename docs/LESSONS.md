# Lessons

**Open, found in review, not yet cured:** the viewer reads through links, so a `.kiln/story.md` or a stream that is a link shows a file from outside the project
in a pane. Older than the panes of this version; decide the read boundary before arbitrary projects are put in view.

One line per mistake: what happened, why, and what catches it now. The rule is in SPEC.md, "Twice is a pattern".

| When | What happened | Seen | What catches it now |
|---|---|---|---|
| 2026-12-22 | Antigravity's plan mode wrote a file on a read-only call | once, can lose work | the deny rules in `hooks/caller.pl`, proven by `tests/recipes-live.sh` |
| 2026-12-22 | Codex could load the person's own hooks, tools or a paid provider | found in review, can cost money | the options in `hooks/caller.pl`, proven by `tests/recipes-live.sh` |
| 2026-12-22 | An agent was renamed and the approval still called the old name | once | `tests/names.sh` |
| 2026-12-22 | Two layers both closed the run, so finishing restarted it | once | a sentence: only the coordinator closes |
| 2026-12-22 | "Finished" without evidence | old Kiln, several times | the gate hook |
| 2026-12-22 | 1,749 lines written before asking what Bash already does | once | a sentence in SPEC.md, "Lightweight is a promise" |
| 2026-12-22 | A checker's `find /` scanned the whole disk for 20 minutes after the run had ended | once | a sentence in `checker.md` and `skeptic.md` |
| 2026-12-22 | A two-command tool got a 1,628-word plan from four planning agents: the author added both answers up | once | planning by stakes in `coordinator.md`; 261 words the next time |
| 2026-12-22 | The run built small edge cases that no promise asked for (three extra tasks) | once | a sentence in `coordinator.md`: told in the delivery, not built |
| 2026-12-22 | Without the program the story lost its reviews and task starts: 7 lines in 14 minutes, one gap of 8 | once | a sentence in `coordinator.md`; the next run told every start, review and pass, longest silence 5 minutes |
| 2026-12-22 | Chained commands made default mode ask the person at every step | once | a sentence in `coordinator.md`: one plain command per call |
| 2026-12-22 | The story never came: a plugin monitor's `when` needs the plugin's name, `on-skill-invoke:kiln:run`; the bare form of the docs never fires, and nothing says so | once | `plugin.test.mjs` |
| 2026-12-22 | Leaving with the left arrow stops a running monitor and asks a frightening question | once | the monitor starts with `kiln:run`, after the brainstorm |
| 2026-12-22 | In the left-arrow list, text typed with no row open starts a new, stray session | twice, in tests | a sentence: the invitation ends with "then Enter" |
| 2026-12-22 | A background subagent as a room: each of its turns woke the main session, and auto mode nags it to hand back a report | once | the room is a background session |
| 2026-12-22 | Words of the brainstorm came into Kiln's session: Claude Code attaches a file that changed after the session wrote it, and Herdr reports a blocked pane | once | Kiln writes `idea.md`, never `words.md`, before the build; `--no-notify` |
| 2026-12-22 | Permission questions in the middle of the talk, from shell commands that a file tool could replace | five times | Da Vinci has no shell and `mkdir` is refused in his room, `agents.test.mjs`; it was a sentence before, and that did not hold |
| 2026-12-22 | The gate took P10 for P1, and closed a screen product with no recording: it matched text loosely and never asked for the journey | found in review, calls unfinished work finished | exact promise IDs and film evidence, tested in the finish suite |
| 2026-12-22 | The person's own staged file would have entered our diff and commit: git takes the whole index unless files are named | found in review, can lose work | a sentence in `coordinator.md`: every diff and commit names its files |
| 2026-12-22 | A new wish on a finished run would have reused the old plan, its approval and its proof: nothing moved them aside | found in review | the old run goes to `.kiln/past/`, and the approval is a line in the plan itself |
| 2026-12-22 | The story dropped the reviews that the coordinator recorded: the monitor listed fewer words than the coordinator writes | found in review | `plugin.test.mjs` runs the monitor's own pattern on every word |
| 2026-12-22 | Antigravity could spend paid credits after the plan's quota: its settings key was unknown to us | found in review, can cost money | `useG1Credits` false in `hooks/caller.pl` |
| 2026-12-22 | After a plain "yes" to Kiln, each step asked for permission: what a command may do ends with its turn | once, 5 questions | Kiln's steps `room` and `run` grant anew when he calls them, and the page of the skill `kiln` allows him to call them, `plugin.test.mjs` |
| 2026-12-23 | The invitation named a pane that nobody could see, and left out the way that works: a Herdr terminal without a space label stays hidden | once, blocked the first start on Windows | the left arrow is always told; a pane is opened only with the label of Kiln's own terminal |
| 2026-12-23 | The room opened in auto although the session was in manual mode: it took the person's default | once | `agents.test.mjs`: the command names the mode |
| 2026-12-23 | A pane that ended by a signal came back as an empty shell | once | then a viewer that ended with 0 on every signal; today panes are opened with `--rm` and Herdr takes a finished one away |
| 2026-12-23 | A pane showed the scout of an earlier run: same folder name, same call name, and the search took any recent transcript | once, in a trial; a view that lies | nothing is searched any more: each pane is given the stream file of its own worker, `plugin.test.mjs` |
| 2026-12-23 | Each pane needed 15 lines of `sed` that the model had to copy exactly, and four panes in a tab became slivers: Herdr halves the last one | once, in trials | `viewer.pl`, one short command for each worker, tried on every family's stream in `plugin.test.mjs`; the layout is Herdr's |
| 2026-12-23 | "Stop" took 2 min 45 s and five more permission questions in manual mode: the words waited for the coordinator's next step, and a refusal sent it to the next request | once, on Windows | Kiln calls `TaskStop` itself, and `run` says so first, `agents.test.mjs` |
| 2026-12-23 | A builder went on after its coordinator was stopped: `TaskStop` ended the workers in one trial and not in the next | once | a sentence in `run`: each worker still in `ListAgents` gets its own `TaskStop` |
| 2026-12-23 | Installed the normal way, Da Vinci's room did not open: `--add-dir` on the plugin's folder needs a trust nobody gives there. All our trials had run from a trusted folder | once, blocks every newcomer | the option is gone, a read rule replaces it; a release is tried from a marketplace install, in a folder never opened before |
| 2026-12-23 | A task was told as passed while two of GPT's three "must fix" were not done; the reasons stood only in `decisions.md` | once, calls unfinished work finished | each finding is answered in its own line, and the gate stops at one without an answer; seen to fail on that run's files, `plugin.test.mjs` |
| 2026-12-23 | A page for one drummer got 395 lines of product, 1,087 of tests and 457,710 clock checks, and nothing to use after 52 minutes: a table of risks asked for more work and nothing asked what the person needed. The first task was rules without a page | once | one question in `coordinator.md`, and slices in the form of the plan; the same vision then gave two tasks instead of nine |
| 2026-12-23 | The list still said "building" after everything had stopped | once, a view that lies | the viewer reads `Stopped:`, `plugin.test.mjs` |
| 2026-12-23 | The first thing a person saw was "2 failed" in red: Kiln and Da Vinci read files that cannot exist yet | every start | they list first, and read only what is there |
| 2026-12-23 | The gate knew no "failed", so an honest failure was softened to "not shown" to get past it | once, in a trial | `failed` and `put off` are words of the gate, `plugin.test.mjs` |
| 2026-12-23 | After the server restarted, Kiln's tabs stayed empty shells for the rest of the build, and the viewer said `in view`: Herdr keeps each pane it shows and brings it back under its old name, which was taken for open | once, a view that lies | then a viewer that looked for such shells; that machinery is gone. What Herdr brings back after a lost power is Herdr's, and the run does not depend on a pane |
| 2026-12-26 | A run said "demonstrated", and its status that another agent had read the last version. GPT had read the one before the mending, and two confirmed faults went out. Eight copies of the run, broken on purpose, passed too: the gate read what the coordinator wrote, not what the lookers wrote | once, calls unfinished work finished | only the gate writes the word, from the lookers' own files and records and on the version they saw; seen to pass all nine before, and to refuse each now, `plugin.test.mjs` |
| 2026-12-26 | Second looks did not end: each became a fresh review of everything, seven on one page | once | the second look in `checker.md`: the finder tries its own cases again and may set one aside with a reason, `tests/finish.sh` |
| 2026-12-26 | "No checker tried P1", though a first look had tried everything: it also answered a finding of the plan, and the gate took it for a mere re-check | once, seen in a rehearsal after the release | the gate asks where the finding came from, `tests/finish.sh` |
| 2026-12-26 | Two builds still mended after two hours. Most of the 29 findings were real losses, but 8 were things their person would hardly meet, and nobody was allowed to just tell them | twice, in rehearsals | what a finding is, in `checker.md`; the rest stands in `ran` and in the handover |

## The finish at handover

An old status could claim success without a current look. The gate reads the workers’ observations and gives the terminal its own line.
A Windows run announced the handover before the coordinator's stop hook could point out an unseen promise. The coordinator reopened proof and moved the delivery page away.
The coordinator now asks the gate before writing that page and handing back to Kiln.

Using or copying the product used to change its version through directory times. The version now follows the declared product content. Checkers, provers and witnesses file JSON outcomes. The caller returns a refusal to the writer before any fact enters the ledger. A checker who could not run a promise records that limit so another checker can try it. A failed retry keeps the finding open.
