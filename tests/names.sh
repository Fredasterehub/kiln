#!/usr/bin/env bash
# Every agent, file and recipe of Kiln that our Markdown names must exist. Takes a second: bash tests/names.sh
cd "$(dirname "$0")/.." || exit 2
kiln=plugins/kiln
bad=0
missing() { echo "$1 names $2, which does not exist"; bad=1; }

while IFS= read -r page; do
  while IFS= read -r name; do
    [ -e "$kiln/agents/$name.md" ] || [ -d "$kiln/skills/$name" ] || missing "$page" "kiln:$name"
  done < <(grep -oE '\bkiln:[a-z][a-z-]*' "$page" | cut -d: -f2 | sort -u)
  while IFS= read -r path; do
    case $path in
      SKILL_DIR*) full=${page%/*}; full=${full%/references}/${path#SKILL_DIR\}/} ;;
      *) full=$kiln/${path#PLUGIN_ROOT\}/} ;;
    esac
    [ -e "$full" ] || missing "$page" "$path"
  done < <(grep -oE '(PLUGIN_ROOT|SKILL_DIR)\}/[A-Za-z0-9_./-]*[A-Za-z0-9_]|(^|[ `(])(recipes|templates|agents|hooks|data|references)/[A-Za-z0-9_./-]+\.[a-z]+' "$page" | sed 's/^[ `(]//' | sort -u)
done < <(find README.md docs/SPEC.md "$kiln" -name '*.md')

[ $bad = 0 ] && echo "Every name exists."
exit $bad
