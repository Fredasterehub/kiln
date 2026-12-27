# Kiln: the spec

The one contract for this version. Builders work from it; when it and the code disagree, one of them is a defect.
Status: 3.3.3, alpha. Built and tried on Linux; one whole run on Windows with Git for Windows, on a build shortly before this one; macOS untried. What was measured is in LESSONS.md and below.

## What Kiln is

Approved by its owner on 23 December 2026. Everything here and in the README agrees with these lines or changes.

1. **You talk about your idea until it's really clear.**
2. **Claude, GPT and Antigravity build it together, the way the best engineers work today.**
3. **You see it working before anyone says "done".**

What does not serve one of the three goes. With Claude alone the second line still holds, with a weaker check, and Kiln says so.

Before each task, test, review and page, one question: **what does this
person need, and what is the smallest thing that truly gives it?** No clock and no quota stands in for the answer. Care goes where harm is: to people,
money, data or secrets.

## Promises, each checked before release

1. **One command** starts a new idea or resumes an interrupted one, in the same folder.
2. **The brainstorm is a conversation:** one question at a time, ideas and pushback, short when the request is clear.
   It never fills the context that later runs the build.
3. **After the brainstorm it runs by itself.** The only planned stop is the plan, and only if the person asked to see it.
4. **Every task gets a new agent** with a brief that fits well inside a clean context.
5. **Whoever builds, another family checks**, when another family is available. When it is not, a fresh agent of the
   same family checks and Kiln says that this is weaker. The story names the family that checked or watched.
6. **It works with Claude alone**, and gets better with Codex, with Antigravity, or with both.
7. **Done means used.** The finished thing was run, each promise was exercised, and the evidence can be opened.
8. **The story is true.** Every line Kiln tells comes from something recorded.
9. **It respects the person's machine:** normal permissions, no paid API or credits for the other families, no fast tier, nothing
   published without a yes, every background agent visible and stoppable. When their own sign-in is billed by use, or
   Kiln cannot tell, that is their choice: Kiln says it once and goes on.

## The path

| Step | Who works | What is left on disk |
|---|---|---|
| Light | Kiln reads the folder and which tools are there | `status.md` |
| Brainstorm | one facilitator with the person, scouts alongside | `vision.md`, `words.md`, `research/*.md` |
| Research | finders go wide, a skeptic checks what the plan will rest on | `research/*.md` |
| Plan | the shape, tried by another family before work depends on it; for a costly fork, minds of each family answer alone first | `plan.md`, `decisions.md`, the filed check of the plan in `facts.json` |
| Build | per task: brief, builder, proof, commit; then another family checks the whole | `tasks/` |
| Prove | a fresh agent runs and uses the product; another family watches the film | `proof/` |
| Deliver | Kiln presents | `delivery.md` |

The run lives in `.kiln/` in the person's project and is readable without Kiln. The product explains itself without the run: somebody with only a
copy can open it, check it and change a rule.

### Vision
One page: what the person will be able to do (promises P1, P2...), how each one will be seen to work, what is left
out, constraints they stated, and one line: if this goes wrong, what happens, and to whom? `words.md` keeps their own sentences, verbatim. When the page and their words
disagree, their words win.

### Plan
The shape, the tasks, the few public places where behaviour is checked, and what a later task needs until the project says it. What the vision says is not said again.
- **Each rule has one home, in the project:** what a person can notice is a sentence of the check, the rest a comment where it works. How to open and check
  it, its limits and what is odd on purpose stand where the project explains itself: in a new one a short README, no manual; in an old one the place it has, or none.
- **A task is a slice:** a narrow but complete path that the person can see or use, never a layer. The first is the smallest one they would already use.
- **Another family tries the shape before work depends on it:** what would break a promise, and what could go.
- Where the best shape is not plain, one slow thinker answers before the plan is written, "what can go?" included. For a costly fork (hard to undo, or
  already failed once), each available family does, alone. The author tests the disagreements and records one choice and why in `decisions.md`.

### Build, just in time
- The brief of a task is written when its turn comes, from the plan and from what was just learned.
- One builder, one task, then it is closed. One task after the other, in the person's own folder. First what exists and what can be removed, then the
  smallest change that works.
- What a builder doubts, left alone or would make smaller stands at the end of its brief. The next builder, the checker and the coordinator read it there.
- A test stands only where the plan or brief says, is seen to fail first, and takes what it expects from the promise, not from the code.
- The commit names the task's own files. A file the person had already changed belongs to them: Kiln asks before a task touches it, commits only what they agreed to, and from then on the file counts as product.
- **Another family checks what is delivered:** the whole milestone; and a part that carries harm by itself, before anything is built on it.
- **A finding counts when a run shows it breaks a promise in this person's ordinary use, or loses work or does harm, however rare.** Any other fault is told in the handover, and the person may ask for it. Reviews and replies form one history. The finder retries
  the repair unless unavailable or from the family that made it. Then an independent checker can take over. With only Claude, a fresh
  Claude checks. The follow-up covers open findings, nearby effects and the reasons to set any aside. Tell the person both outcomes.
- A fix that fails again means the brief or the plan is wrong. Kiln recuts it instead of pushing harder.
- Something to see is shown to the person as soon as it exists: Kiln opens the picture itself, unasked, and says what it is.

### Prove
Passing tests are necessary and never sufficient. A fresh agent that built nothing, and is told nothing about what is expected, starts the real product
the way the person would and walks every promise. It works on any project, also without a Kiln run before it. For something with a screen: a picture per
promise and one film of the journey, which opens on what the thing is for and shows the pointer. For a command or a service: the real session, as text.
- The prover records `shown`, `failed` or `not shown` for each active promise and leaves evidence. The voice records any deferral on
  the page in the person’s own words. A new promise needs its own evidence. A change in which promises are put off leaves the proof of the remaining promises in place.
- For a screen, another family names the film and the moment for every active promise. Antigravity watches the film. GPT uses stills
  and pictures. Without another family, Kiln describes the weaker Claude-only check. A contradiction stays visible until a witness
  confirms the evidence.
- A product change requires a new proof on the final version. Keep old proof in `.kiln/past/proof-<n>/` with its calls.

Before writing `delivery.md`, the coordinator runs `hooks/gate.sh` in the project. It checks the filed facts against the agreement and product.
The coordinator sends a reason a worker can still answer back for work and reads the gate again. Once ready to hand over, the coordinator writes
the directions, marks the step done and ends with `DELIVERED`. If every promise is put off, there is no proof to run and the gate says so.
A **demonstrated** result needs a current
review and proof, the required plan and milestone looks, every finding resolved, and evidence for every active promise. A screen also
needs a film and an outside family's moments, or a filed reason nobody could watch. The gate tells the person when a check came from the builder's own family.

Kiln opens each job with a role, family, product version and the promises it is to try; only those can count as checked by it. Its caller runs an outside worker and files one validated JSON answer
from the completed turn. Claude workers inside the session file through the same command. A refused answer leaves the facts untouched.
The streams still show work in progress. A Codex turn that reports it is waiting for the network ends with the thread ID, so the job
can resume after reconnection.

The product version covers the content of Git-tracked product files and any extra product files Kiln lists explicitly. Runtime files
created outside those paths stay outside the comparison. The proof begins in a fresh folder and is sealed when the report files.
A changed promise gets a new ID. A deferral keeps its old evidence and reason. Findings close when every replay case holds on the
changed product or a checker agrees to leave it with a reason.

The gate cannot see behind links or inside remote services. It trusts the filed outcomes. Someone who deliberately edits those facts
can mislead it.

### A new wish on a finished run
The voice first moves the old plan, tasks, crew, jobs, facts, calls, proof and delivery into `.kiln/past/<n>/`, where they stay readable; the status is
rewritten last, so an interrupted move starts again. The page, the
words, the research, the decisions and the lessons stay in use. The approval of a plan is a line in that plan, so it leaves with it.
Task ids are never used twice.

## Who talks and who works: three layers

1. **The person.** Decides what they want, and can speak at any time.
2. **The orchestrator: Kiln's voice, the session they typed in.** Keeps the whole picture, steers with the person's words,
   tells the story. It never hosts the brainstorm and reads no code, diff, transcript or agent report. It must still be
   fresh when the build ends.
3. **The coordinator.** A background agent that gets the work done: research, plan, build, prove. It spawns one new agent
   per task, calls the other families through the recipes, and keeps the grunt work and its tokens away from the
   orchestrator. It starts from the path of `.kiln/` alone, is replaced by a new one at each milestone, and never writes
   product code. What it leaves on disk is the handover: a new coordinator, or a new orchestrator, continues from
   `status.md` and the files, with no memory.

Below the coordinator are the workers: one task each, then closed. Workers start no agents.

**The brainstorm has its own room.** The facilitator, Da Vinci, is a separate agent with its own context, made for a
conversation that may last two hours. Kiln spawns it, then tells the person in one line how to step into that room and
how to come back. They talk there directly. Scouts report to the facilitator, not to the orchestrator.
He has no shell, and his scouts are Claude agents, with the model of the person's `seats.md`: a command could stop the talk with a permission question. Only `vision.md`
and `words.md` come out, plus one line saying the vision is ready.
- Hard requirement: no turn of the brainstorm enters the orchestrator's context or wakes it.
- **The room is a background session** that Kiln starts with the facilitator agent. In: left arrow, choose Da Vinci, Enter.
  Out: left arrow, Esc. Both on an empty line. Same window. Fallback: `claude attach <id>` in a second terminal. Both are always told, also when a pane was opened.
- **The workers stand in another list,** under the prompt: down arrow to the coordinator, Enter, then to the one at work; back by `main`. Esc in the view of
  a working agent stops it, and the left arrow during a build asks to stop it (`Stay`): Kiln says so in one line when the build starts.
  The room carries the project's name, since that list shows every session of the person, and works in the mode of Kiln's own session.
- When the vision is ready the person comes back and says a word. The coordinator and the story start then.
- A closed terminal loses nothing: a new facilitator resumes from `words.md` and the notes.

**Rules that hold across the layers**
- No agent opens, quotes or sends a secret. A task that needs one names the variable, never its value. This stands on every role's own page and in the form for an
  outside call, so nobody has to pass it on. An outside worker reads its page itself, by its path.
- A `.kiln/` without `status.md` is not this Kiln's; `STATE.md` or `state.json` in it shows an older one. A link or a repository of its own stays where it is. Else, with the person's yes, it is set aside whole and unchanged in the first free `.kiln-old/`, which Git ignores; what Git already had moves with `git mv`, so no commit drops it. With a no, or if a step fails, nothing more is moved or written.
- The person's words go to disk in `words.md` before anyone acts on them. A changed promise is written in `vision.md`.
- The coordinator asks only when the vision cannot answer and a wrong guess would be expensive. The orchestrator puts the
  question, one at a time, with a recommendation.
- **The story arrives by itself:** a plugin monitor follows `story.md` and wakes the orchestrator for each recorded beat, not for
  every call. A question and the end reach it through the coordinator's last message.
- **An ended coordinator is replaced at once** after a milestone or a break. After a plan, a question or a block, only when the
  person has answered, also across a restart.
- **"Stop" is immediate.** Kiln stops the coordinator itself, then each worker still running, looks that no command is left, and only then
  records their words and a line `Stopped:` in the status. `/kiln` greets them with it, and a yes continues. Without that line, a
  coordinator that may still be alive is never doubled without asking.
- **A refused permission is an answer.** The coordinator finds a way that needs none, or ends with a question.
- **Permissions stay the person's.** Kiln works in any mode they chose: default with prompts, auto, or bypass. It
  recommends auto for the unattended part and never switches a mode or asks for bypass.

**Measured on Claude Code 2.1.357, 22 December 2026:** a subagent opened from the panel reports to the main session at every
stop (11 of 11), so it cannot host the brainstorm. A background session never does, in default, auto and bypass modes, and
it survives a closed terminal. Agent teams were not tried: experimental, and teammates report to the lead by design.
Tried again on 2.1.358, 26 December: the same at every stop (4 of 4), and his row leaves the list at his first question. A command that only waits keeps the row, not the
silence (3 of 3 questions reached the main session), so the room stays.

## Seats: roles, never product names

| Role | Good at | Preferred order of families |
|---|---|---|
| `facilitator` | talking with the person | claude |
| `scout` | finding facts, with sources | claude, gpt; antigravity as a second net for a wide search |
| `skeptic` | verifying claims and code | gpt, claude, antigravity |
| `thinker` | slow, deep reflection on one expensive decision | antigravity, gpt, claude |
| `author` | deciding and writing the plan | claude |
| `builder` | code | claude, gpt, antigravity |
| `checker` | review of a builder's work; never the builder's family when another exists | gpt, antigravity, claude |
| `prover` | running and using the product | claude, gpt |
| `witness` | watching the proof, never of the prover's family | antigravity, gpt |

- The table is data: `seats.md` ships defaults, a project may override them in `.kiln/seats.md`.
- A model that the person's account does not offer: the call goes once more with the tool's own default model, and the story says so in one line. Only
  when that is refused too does the work go on without the family.
- **The families work together.** Claude makes and proves, GPT doubts, Antigravity thinks before and watches after. Kiln uses those that are there.
- **Who works is the person's choice.** The first time, Kiln says in one line whom it found and who will do what, and that a word changes it. That is no question. The
  choice is kept in `.kiln/seats.md`. What is left of a subscription is their matter: Kiln does not watch or ration it. Only `/kiln:doctor` shows it, when they ask.
- **A refused call** stops nothing: the work goes on without that family, and the story says so in one line.

## The hands: Bash, text files and two or three small hooks

The Perl caller starts outside workers, validates their answers and files their facts. Shell hooks read the run at handover. Perl also powers the optional Herdr viewer.

- The recipes keep each CLI’s protections and give every call a name, stream and exit file. Codex omits the person’s hooks and tools.
  Antigravity cannot guarantee that and says so.
- `.kiln/` keeps the agreed page, the person’s words, research, plans, tasks, crew, jobs, accepted facts, proof, delivery and story in plain files.
  The coordinator updates the status bookmark. Each person or worker supplies their own observations.
- SessionStart points at an open run or keeps a prior delivery quiet. At Stop, a delivery triggers a fresh reading.
  The main session's Stop hook prints the gate's result directly in the terminal. A receipt in session scratch silences repeats.
  A broken gate leaves the person free to stop. An open question or an interrupted run with no delivery stays quiet.
- **The story**: a plugin monitor follows `story.md`. Nothing more.

### In Herdr, the crew is seen

Herdr groups the workers by step: Research & plan, Build and Proof. Each worker has a pane named for their work. Da Vinci uses a native `claude attach` pane. The story follows `.kiln/story.md` beside Kiln.

A worker’s pane appends the words from their stream and the findings or outcomes filed for their job. Every pane closes when its worker has finished, with or without a finding: the story tells what was found, and the files keep it. No pane reports an error or a block to Herdr, which would call the person for something that is in hand. The gate still decides the result.

Herdr handles layout, width and scrollback. The viewer reads the files the workers already write. Closing a pane leaves their work running.

## Lightweight is a promise

Kiln is a folder of Markdown and a few tiny hooks: no dependency, no build step, no background service (the brainstorm room is a
Claude Code session the person can close). No page and no code has a limit on its size: each is written so that a stranger can read
it. A new line replaces one or earns its place. Before
writing code, ask what Claude Code, Bash or a sentence already does. When a fix can be a deletion, it is a deletion.

## Twice is a pattern: from sentence to check

- **It came back, or did harm once** (lost data, spent money, leaked a secret, called something finished that is not): it is designed away. If it cannot be, a
  type or a lint rule stops it; if not that, a test; only then words. The check is seen to fail on the real mistake, then pass.
- A rule whose mistake can no longer happen is dropped, and so is a check that refuses good work. Checks do not pile up.

**In the projects Kiln builds:** the coordinator keeps `.kiln/lessons.md` and reads it before each brief. Checks go in the
project's own tests and lint, so they stay useful without Kiln. A hook in the person's settings is proposed, never installed
silently.
**For Kiln itself:** the same rule, in `docs/LESSONS.md`. A hook or a script enters the plugin only with its line there.

## Voice

Kiln speaks in the first person: ancient, dry, patient, on the person's side. Fact first, then one breath of style.
Bad news is told first and plainly. The crew names of version 1 return (Da Vinci at the sketchbook, Sherlock's scouts,
Argus with a hundred eyes, and the rest), in the story only, never in technical records. A step opens with a banner and
a line; a task closes with one line; silence in between. No walls of text.
The coordinator writes the story in that voice, so Kiln passes its lines on nearly as they are. Workers giving a plain answer lead with the result.
For a filed check the viewer reads findings, replays and untried promises from the answer fields. Provers and witnesses file the result for each promise.

## Left out of this version
Its own server or daemon, other machines, tasks in parallel, publishing or deploying the person's product without being
asked, and any claim that was not observed.

## Owed to others
Ideas, in our own words, from Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack) (the smallest change, subtracting first, findings proven by a run, mistakes
designed away, a verification any agent can repeat) and from [Matt Pocock's skills](https://github.com/mattpocock/skills) (tasks as thin complete slices, tests only at agreed
public places). Both are MIT.
