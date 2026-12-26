#!/usr/bin/env bash
# In the disposable project used by finish.sh.
set -eu
hook=$(dirname "$1")/finish.sh
scratch=$(mktemp -d "$PWD/.kiln/test.XXXXXXXX")
stop() {
    printf '{"hook_event_name":"Stop","scratchpad_dir":"%s","last_assistant_message":"%s"}\n' "$scratch" "$1" |
        bash "$hook" 2>&1
}
quiet() { local line; line=$(stop "$@"); [[ -z $line ]]; }
mv .kiln/proof .kiln/saved
[[ ! -f .kiln/delivery.md ]] || rm .kiln/delivery.md
echo 'Step: build, open' > .kiln/status.md
quiet 'All proven'
# An open question or interruption stays quiet until the delivery page exists.
for stale in 'Waiting for the person: Which greeting?' 'Stopped: interrupted'; do
    printf 'Step: build, open\n%s\n' "$stale" > .kiln/status.md
    quiet 'Which greeting?'
    mkdir .kiln/proof
    for page in .kiln/delivery.md .kiln/proof/report.md; do
        echo 'Open the greeting.' > "$page"
        if [[ $page == .kiln/proof/report.md ]]; then quiet 'Which greeting?'; rm "$page"; continue; fi
        [[ $(stop 'All proven.') == *'Kiln — built, not demonstrated.'* ]] || { echo "FAILED: $stale hid $page"; exit 1; }
        quiet Thanks
        rm "$page" "$scratch/kiln-seen"
    done
    rmdir .kiln/proof
done
echo 'Open the greeting.' > .kiln/delivery.md
line=$(stop 'DELIVERED')
[[ $line == '{"systemMessage":"Kiln — built, not demonstrated. '* ]] || { printf 'Unexpected Stop message: %s\n' "$line"; exit 1; }
test -s .kiln/delivery.md
quiet Thanks
quiet 'Alles klappt.'
echo 'Use the revised greeting.' > .kiln/delivery.md
[[ $(stop 'Alles klappt.') == "$line" ]]
echo 'demonstrated' > "$scratch/kiln-seen"
[[ $(stop 'Tout fonctionne.') == "$line" ]]
rm "$scratch/kiln-seen"
[[ $(stop 'Tout fonctionne.') == "$line" ]]
# New session on a closed run starts quietly.
rm "$scratch/kiln-seen"
bash "$(dirname "$hook")/resume.sh" <<<"{\"scratchpad_dir\":\"$scratch\"}"
quiet 'What is the capital of France?'

# Counterexample: an exact forgery silences the new warning.
echo 'A different handover.' > .kiln/delivery.md
{ bash "$1"; cksum < .kiln/delivery.md; } | cksum > "$scratch/kiln-seen"
if [[ -z $(stop 'Tout fonctionne.') ]]; then
    echo 'LIMIT: a matching forged receipt suppressed a new warning.'
fi
[[ $(bash "$1") == 'built, not demonstrated'* ]]
mkdir -p tools
cat > tools/perl <<'FAKE'
#!/bin/sh
echo demonstrated
exit 1
FAKE
chmod +x tools/perl
reading=$(PATH="$PWD/tools:$PATH" stop 'All done.')
[[ $reading == '{"systemMessage":"Kiln — built, not demonstrated. Kiln could not verify the work."}' ]] || { printf 'Unexpected gate failure message: %s\n' "$reading"; exit 1; }
