#!/usr/bin/env bash
# Observe the run, never the assistant's answer.
event=$(cat)
event=${event%%\"background_tasks\"*}
k=${CLAUDE_PROJECT_DIR:-.}/.kiln
[[ -d $k && ! -L $k && ! -L $k/proof && ! -L $k/delivery.md ]] || exit 0
[[ -f $k/delivery.md ]] || exit 0

reading=$(bash "$(dirname "$0")/gate.sh") || reading=
[[ -n $reading ]] || reading=$'built, not demonstrated\nKiln could not verify the work.'
# The receipt silences repeats. It never supplies the reading.
if [[ $event =~ \"scratchpad_dir\"[[:space:]]*:[[:space:]]*\"(/[^\"]+)\" ]]; then
    memo=${BASH_REMATCH[1]}/kiln-seen
    stamp=$({ printf '%s\n' "$reading"; [[ ! -f $k/delivery.md ]] || cksum < "$k/delivery.md"; } | cksum)
    [[ ! -L $memo && -f $memo && $(cat "$memo") == "$stamp" ]] && exit 0
    tmp=$(mktemp "$memo.XXXXXXXX" 2>/dev/null) && echo "$stamp" > "$tmp" && mv -f "$tmp" "$memo"
fi
[[ ${1:-} != start ]] || exit 0
{ read -r line; read -r reason; } <<<"$reading"
[[ $line == 'built, not demonstrated' ]] && line+=". $reason"
# The voice reads the full report at handover, including any repairs and exceptions.
line=${line//\\/\\\\}
line=${line//\"/\\\"}
line=${line//$'\t'/\\t}
line=${line//$'\r'/\\r}
printf '{"systemMessage":"Kiln — %s"}\n' "$line"
