# Start quietly on a previous handover, or point at work in progress.
run=${CLAUDE_PROJECT_DIR:-.}/.kiln
[ ! -L "$run" ] && [ ! -L "$run/status.md" ] || exit 0
if { [ ! -L "$run/delivery.md" ] && [ -f "$run/delivery.md" ]; }; then
    exec bash "$(dirname "$0")/finish.sh" start
fi
[ -f "$run/status.md" ] && grep -q '^Step: ' "$run/status.md" || exit 0
grep -q '^Step: deliver, done[[:space:]]*$' "$run/status.md" && exit 0
cat <<'TEXT'
This folder holds an open Kiln run. .kiln/status.md says where it stands and what comes next; /kiln picks it up.
If this conversation was already Kiln's, its instructions still hold. Unless the status says `Stopped:`, its agents and their commands may
be at work, after a compaction and even after a restart: a second coordinator would write over the first, so ask before starting one.
TEXT
