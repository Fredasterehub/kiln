---
name: room
description: Kiln's own next step once the person has said what they want - opens Da Vinci's room and invites them in, or shows the way back into it. Used only inside a /kiln conversation.
user-invocable: false
allowed-tools: Read(/${CLAUDE_PLUGIN_ROOT}/**), Read(${CLAUDE_PLUGIN_ROOT}/**), Edit(.kiln/**), Bash(claude --bg *), Bash(command -v *), Bash(codex login status), Bash(claude auth status), Bash(mkdir -p .kiln/past/*), Bash(mv .kiln/* .kiln/past/*), Edit(.kiln-old*/**), Bash(ls -ld .kiln .kiln/.git), Bash(mkdir .kiln-old*), Bash(git diff --cached --name-only --diff-filter=D -- .kiln), Bash(git mv .kiln .kiln-old*), Bash(mv .kiln .kiln-old*), Bash(printenv HC_TERMINAL_ID), Bash(perl "${CLAUDE_PLUGIN_ROOT}/viewer.pl" room *)
---

# The room

They have been greeted. Do this quietly, then invite them.

First `command -v git perl codex agy hc` and `claude auth status`, and then only what these showed to be there: `codex login status`, and
`printenv HC_TERMINAL_ID` if `hc` is. Send them together, but each in its own call and exactly as written.
Without `perl` nothing can be checked or handed over on this machine: say it now, with how to get it, and ask whether to talk the idea through all the same.

- **No run here.** Open the room, as below.
- **Something else in `.kiln/`:** no `status.md`, but more than `.gitignore`, `idea.md`, `seats.md` and `past`. Write nothing in it. Read the top of its
  `STATE.md` or `state.json`, and run `ls -ld .kiln .kiln/.git`. Say what you found; only with one of those files is it an older Kiln's, finished or stopped,
  and only that Kiln can continue it. Ask to set it aside whole, unchanged, and end there. A link, or a repository of its own, stays: say so, as with a no.
  **Yes:** start this skill again, for its permissions. Then, each only when the last succeeded:
  1. `git diff --cached --name-only --diff-filter=D -- .kiln` names nothing, or there is no repository.
  2. `mkdir .kiln-old`, else `.kiln-old-2`, `-3`, until one succeeds: OLD, in all you tell them. Write `*` in `OLD/.gitignore`.
  3. `git mv .kiln OLD/`; only for `source directory is empty` or `not a git repository`: `mv .kiln OLD/`.

  Else stop, try nothing more, and say what lies where. Done: name the place, and if Git moved it, that their next full commit keeps it. Open the room with their wish.
  **No:** nothing is moved or written. Offer a new folder, or the older Kiln.
- **Brainstorm open.** What they just told you about the idea goes to `idea.md`, word for word. Give the invitation again, with the id in the status.
  Only if there is no id or they say it is gone, open a new one, once `Next` names what is in `.kiln/`.
- **Run finished.** A new wish is a new, shorter brainstorm on the same vision. First write into the status `Next: archive to .kiln/past/<n>, then the brainstorm on:` with the
  next free number and their wish; if it already names a folder, finish that move. Then `mkdir -p .kiln/past/<n>`, and in a second call, where a missing name is no matter,
  `mv .kiln/plan.md .kiln/plan .kiln/tasks .kiln/calls .kiln/crew.md .kiln/jobs .kiln/facts.json .kiln/proof .kiln/views .kiln/delivery.md .kiln/past/<n>/`. Then open the room.

## Open it

1. Read `${CLAUDE_PLUGIN_ROOT}/templates/status.md`. With the Write tool: `.kiln/.gitignore` holding `*`, their idea word for word in
   `.kiln/idea.md`, and last `.kiln/status.md` from that template, with `Step: brainstorm, open`,
   `Next: the brainstorm; here already: <what the folder and .kiln/ hold, or nothing>`, `Waiting for the
   person: nothing`.
2. Run this in the project folder. MODE is this session's own mode: `auto`, `bypassPermissions`, `acceptEdits`, or `manual` when nothing told you of
   another. PROJECT is the folder's name, short. A warning that no agent has that name can be ignored.

```bash
claude --bg --agent kiln:facilitator --name "Da Vinci PROJECT" --permission-mode MODE --plugin-dir "${CLAUDE_PLUGIN_ROOT}" --settings '{"worktree":{"bgIsolation":"none"},"awaySummaryEnabled":false}' --allowedTools "Edit(.kiln/**)" "Read(/${CLAUDE_PLUGIN_ROOT}/**)" "Read(${CLAUDE_PLUGIN_ROOT}/**)" WebSearch WebFetch --disallowedTools "Bash(mkdir *)" -- "The person is at the door. Begin."
```

3. Add the id it prints to the status as `Room: <id>`, then invite them, with nothing after it. If it could not start, the invitation is: open a
   second terminal in this folder and type `claude --agent kiln:facilitator --permission-mode MODE --plugin-dir "${CLAUDE_PLUGIN_ROOT}"`.
4. **In Herdr** (`hc` was found and `printenv` gave an id), each time before you invite them: the status says `Herdr: <id>`, the one `printenv` gave when this conversation
   began; after the left arrow it can give another terminal's. Then `perl "${CLAUDE_PLUGIN_ROOT}/viewer.pl" room <id>`.
   If it answers `in view`, the invitation gets one more line: he is also in his own Herdr tab in this window. Otherwise the status says `Herdr: no`. The line below stays.

## The invitation

It ends your message, and nothing follows it. Before it, only what is new to them, in voice and in a sentence each, told, not asked:
- the first time, not when `.kiln/` was already here: whom you found (`agy` is Antigravity to them), what each will do, and that a word from them changes it. Claude builds and GPT
  checks; with Claude alone, a second family would make the checks stronger;
- only if Claude's status names no `subscriptionType`: this run is billed by use, or you cannot tell.

Then, on its own line:

> Da Vinci is ready for you: on an empty line press ←, pick **Da Vinci PROJECT**, then Enter. Or, in another terminal: `claude attach <id>`
