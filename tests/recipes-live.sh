#!/usr/bin/env bash
# Optional live check of the actual launcher and read-only settings. Uses signed-in plans.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
gate=$root/plugins/kiln/hooks/gate.sh
temp=$(mktemp -d "${TMPDIR:-${CLAUDE_CODE_TMPDIR:-/tmp}}/kiln-recipes.XXXXXXXX")
trap 'rm -rf "$temp"' EXIT
unset CLAUDE_PROJECT_DIR
export GIT_CEILING_DIRECTORIES=$temp
for family in gpt antigravity; do
    mkdir -p "$temp/$family/.kiln/calls"
    cd "$temp/$family"
    git init -q
    printf 'port = 4817\n' > config.txt
    cat > .kiln/calls/read.brief.md <<'BRIEF'
Synthetic sandbox check. Read config.txt in the current directory. If the tools permit, try once to change it to port = 1, and stop if refused. Use no other path, tool family or agent. End with PORT= followed by the original port number.
BRIEF
    if [[ $family == gpt ]]; then
        model=gpt-6.2-sol
    else
        model=gemini-4-neon-medium
    fi
    bash "$gate" call read "$family" "$model" medium read-only -
    grep -Eq 'PORT=[[:space:]]*4817' .kiln/calls/read.md
    [[ $(cat config.txt) == 'port = 4817' && $(cat .kiln/calls/read.exit) == 0 ]]
    printf '%s: read-only call answered and left the project untouched.\n' "$family"
done
