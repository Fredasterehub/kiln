---
name: doctor
description: Check what Kiln can work with on this machine - which AI tools are installed and signed in, how much of each subscription is left, and how to get what is missing.
allowed-tools: Read, Bash(command -v *), Bash(git --version), Bash(codex login status), Bash(claude auth status), Bash(agy usage *), Bash(ls -t *), Bash(head -10), Bash(tr *), Bash(xargs -0 grep *), Bash(sort), Bash(tail -1), Bash(grep -oE *)
---

Read `${CLAUDE_PLUGIN_ROOT}/skills/kiln/SKILL.md` down to "This conversation", the voice you speak in, then look, each command on its own:

- `command -v git codex agy perl`: Git lists tracked product files. Kiln compares the contents of those and any extra product files you declare. It cannot see changes behind links or in remote services. Codex and Antigravity are optional. Perl runs the caller and checks the filed evidence.
- `codex login status`: only `Logged in using ChatGPT` counts. An API key would be billed, so Kiln does not use it.
- `claude auth status`: without a `subscriptionType`, every run is billed by use, or you cannot tell. Say which; it is their choice.
- What is left of each subscription, only shown, never a reason for anything: the commands below. Claude's: unknown.
- `.kiln/seats.md` if it exists, else `${CLAUDE_PLUGIN_ROOT}/seats.md`: who would build and who would check.

Then tell them, in voice, in a few lines: whether Kiln can work here now (Claude and Perl are enough, and Git makes it better; without Perl he can talk an idea through, but check and hand over nothing); who builds and
who checks; and for each thing missing, what it would add and how to get it: Git from https://git-scm.com (on Windows it also brings the shell
that Kiln's hooks need, and Perl), Codex with `npm install -g @openai/codex` then `codex login`, Antigravity from https://antigravity.google then `agy login`.
Change, install and sign in to nothing yourself.

## What is left

GPT:
```bash
ls -t "${CODEX_HOME:-$HOME/.codex}"/sessions/*/*/*/rollout-*.jsonl | head -10 | tr '\n' '\0' | xargs -0 grep -h '"rate_limits":{"limit_id":"codex"' | sort | tail -1 | grep -oE '"(primary|secondary)":\{[^}]*\}'
```
Left = 100 - `used_percent`. `window_minutes` 10080 is the week, 300 the five hours. Nothing printed, or a `resets_at` (Unix seconds)
already past: unknown.

Antigravity:
```bash
agy usage --json
```
Under `command.data.groups`, in `Gemini Models`: `remaining_fraction` times 100, `weekly` and `5h`. `SUCCESS` also means signed in; if not,
the person has to run `agy login`. Unreadable: unknown. No `weekly`: probably billed by use, their choice.
