#!/usr/bin/env bash
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
gate=$repo/plugins/kiln/hooks/gate.sh
kept=${1:-${KILN_KEPT_RUNS:-}}
scratch=$(mktemp -d "${TMPDIR:-${CLAUDE_CODE_TMPDIR:-/tmp}}/kiln-finish.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
unset CLAUDE_PROJECT_DIR
export GIT_CEILING_DIRECTORIES="$scratch"
mkdir -p "$scratch/build/.kiln/calls" "$scratch/bin"
cd "$scratch/build"
expect() { [[ $1 == *"$2"* ]] || { printf 'Expected %s in:\n%s\n' "$2" "$1"; exit 1; }; }
run() { bash "$gate" "$@"; }
refused() {
    local before result
    before=$(cat .kiln/facts.json 2>/dev/null || :)
    if result=$(run "$@" 2>&1); then printf 'Expected refusal: %s\n' "$*"; exit 1; fi
    [[ $before == "$(cat .kiln/facts.json 2>/dev/null || :)" ]]
    printf '%s\n' "$result"
}
file() {
    printf '%s\n' "$2" > .kiln/draft.json
    run file "$1" .kiln/draft.json
}
reject_file() {
    printf '%s\n' "$3" > .kiln/draft.json
    expect "$(refused file "$1" .kiln/draft.json)" "$2"
}
capture() { printf 'Hello, Ada!\n' > ".kiln/proof/$1.txt"; }

# An agreement with every promise put off needs neither a product nor a proof.
mkdir -p "$scratch/deferred/.kiln"
(
    cd "$scratch/deferred"
    printf 'Crew: claude alone\n' > .kiln/crew.md
    printf 'Show: command\n## Promises\n- **P1. Say hello.** Put off: "another day"\n' > .kiln/vision.md
    [[ $(run) == $'built, not demonstrated\nNo promise was left to show.\nP1: put off. "another day"' ]]
)

cat > "$scratch/bin/codex" <<'CLI'
#!/usr/bin/env bash
set -eu
if [[ $1 == login ]]; then printf '%s\n' "${LOGIN_RESULT:-Logged in using ChatGPT}"; exit 0; fi
[[ -z ${OPENAI_API_KEY:-}${CODEX_API_KEY:-}${CODEX_ACCESS_TOKEN:-} ]] || exit 3
file= model= schema=
while (($#)); do
    case $1 in
        -o) file=$2; shift ;;
        --model) model=$2; shift ;;
        --output-schema) schema=$2; shift ;;
    esac
    shift
done
if [[ -n $schema ]]; then test -s "$schema"; fi
printf '{"type":"thread.started","thread_id":"12345678-abcd-abcd-abcd-1234567890ab"}\n'
if [[ $model == unavailable || $model == default ]]; then
    printf '{"type":"turn.failed","error":{"message":"Model is not supported"}}\n'
    exit 1
fi
if [[ ${FAIL_ROUTE:-0} == 1 ]]; then
    printf '{"type":"turn.failed","error":{"message":"workspace routing discovery failed"}}\n'
    exit 1
fi
if [[ ${INTERRUPT:-0} == 1 ]]; then
    trap 'exit 0' INT
    kill -INT "$PPID"
    sleep 3
    exit 0
fi
if [[ ${BREAK_LINK:-0} == 1 ]]; then
    printf '{"type":"error","message":"Reconnecting... waiting for network (mock failure)"}\n'
    sleep 20
    exit 1
fi
cat > "$file" < "${file%.kiln*}.kiln/mock.json"
printf '{"type":"item.completed","item":{"type":"agent_message","text":"A synthetic answer"}}\n'
printf '{"type":"turn.completed"}\n'
CLI
cat > "$scratch/bin/agy" <<'CLI'
#!/usr/bin/env bash
set -eu
[[ -z ${GEMINI_API_KEY:-}${GOOGLE_API_KEY:-} ]] || exit 3
if [[ $1 == --model && ( $2 == unavailable || $2 == default ) ]]; then
    printf 'Invalid model\n' >&2
    exit 1
fi
if [[ ${FAIL_PLAN:-0} == 1 ]]; then
    printf '{"event":"result","result":{"status":"ERROR","error":"plan model not specified"}}\n'
    exit 1
fi
printf '{"event":"init","init":{"model":"gemini-probe"}}\n'
printf '{"event":"step_update","step_update":{"step_type":"agent_response","text_delta":"Preamble.","state":"DONE"}}\n'
printf '{"event":"result","result":{"status":"SUCCESS","response":"Preamble and response","structured_output":%s}}\n' "$(cat .kiln/mock.json)"
CLI
chmod +x "$scratch/bin/"*
export PATH="$scratch/bin:$PATH"

printf 'Crew: claude gpt antigravity\n' > .kiln/crew.md
cat > .kiln/vision.md <<'PAGE'
Show: command
## Promises
- **P1. Greet the person.** Say hello.
- **P10. Remember the name.**
  See it on a second run.
PAGE
mkdir src
printf 'Product source.\n' > src/secrets.py
clean='{"ran":"The greeting command.","found":[],"tried":[],"untried":[]}'
inventory=$(run list)
[[ -z $inventory ]]
expect "$(refused version)" 'There are no product files in the release'
expect "$(refused open unlisted checker claude product)" 'There are no product files in the release'
[[ ! -e .kiln/jobs/unlisted.json ]]
expect "$(run)" 'built, not demonstrated'
expect "$(run)" 'There are no product files in the release'

# Names reach the next invocation byte for byte. Two byte sequences that look alike stay distinct.
mkdir -p "$scratch/names/.kiln"
(
    cd "$scratch/names"
    accent="coût.sh"
    echo hello > "$accent"
    before=$(run release "$accent")
    [[ $(run version) == "$before" ]]
    expect "$(run list)" '"coût.sh"'
    echo goodbye > "$accent"
    [[ $(run version) != "$before" ]]

    if [[ $OSTYPE != msys && $OSTYPE != cygwin ]]; then
        raw=$'co\373t.sh'
        unusual=$'A:\\quote"\t\n.sh'
        echo hello > "$raw"
        echo hello > "$unusual"
        before=$(run release "$accent" "$raw" "$unusual")
        [[ $(run version) == "$before" ]]
        expect "$(run list)" 'bytes "coût.sh"'
        expect "$(run list)" '"A:\\quote\"\t\n.sh"'
        echo goodbye > "$raw"
        [[ $(run version) != "$before" ]]
    fi
)

# A plan can be checked before there is a product. Its own contents are what the reviewer saw.
mkdir -p "$scratch/plan-only/.kiln"
cp .kiln/{crew,vision}.md "$scratch/plan-only/.kiln/"
(
    cd "$scratch/plan-only"
    printf '### M1. Greeting\n' > .kiln/plan.md
    run open early-plan checker claude plan
    printf 'Use the POSIX shell.\n' >> .kiln/plan.md
    reject_file early-plan 'The plan changed' "$clean"
    run open revised-plan checker claude plan
    file revised-plan "$clean"
)

# An explicit declaration brings a person's file into the release, with or without Git.
mkdir -p "$scratch/own/.kiln" "$scratch/own/src"
(
    cd "$scratch/own"
    printf "The person's own files: src/\n" > .kiln/status.md
    echo product > README
    echo 'agree to release' > src/approved.sh
    echo 'still private' > src/notes.txt
    for track in no yes; do
        if [[ $track == yes ]]; then
            git init -q
            git add README src
        fi
        run release README
        [[ $(run list) != *src/* ]]
        before=$(run release README src/approved.sh)
        [[ $before != *'outside the release:'*'approved.sh'* ]]
        expect "$(run list)" '"src/approved.sh"'
        [[ $(run list) != *notes.txt* ]]
        before=$(run version)
        echo change >> src/approved.sh
        [[ $(run version) != "$before" ]]
        expect "$(refused release .kiln/status.md)" 'Cannot include .kiln/status.md as a product file.'
    done
)

# A plan check may record limits, but a product look in another scope does not clear an omission.
mkdir -p "$scratch/recheck/.kiln"
cp .kiln/{crew,vision}.md "$scratch/recheck/.kiln/"
(
    cd "$scratch/recheck"
    printf 'Product.\n' > app
    run release app
    printf '### M1. Greeting\n### M2. Saved name\n' > .kiln/plan.md
    incomplete='{"ran":"The greeting command.","found":[],"tried":[],"untried":[{"promise":"P1","reason":"The check could not launch the product."}]}'
    run open limited-plan checker claude plan
    file limited-plan "$incomplete"
    run open earlier checker claude M1 P1
    file earlier '{"ran":"The greeting command.","found":[{"kind":"promise","target":"P1","cases":["Read the greeting."],"observation":"The greeting drops the name."}],"tried":[],"untried":[]}'
    echo Mended >> app
    run open limited-review checker claude M1
    expect "$(file limited-review "$incomplete")" 'Not tried P1. The check could not launch the product.'
    run open other-review checker claude M2
    file other-review "$clean"
    run open repair-only checker claude M1 earlier-1
    file repair-only '{"ran":"The greeting command.","found":[],"tried":[{"finding":"earlier-1","result":"retried","cases":["held"],"reason":"The name appears in the greeting."}],"untried":[]}'
    shown_both='{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    run open proof prover claude
    capture P1
    capture P10
    file proof "$shown_both"
    expect "$(run)" 'A checker still needs to try P1 in M1 on this version.'
    run open replacement checker claude M1
    file replacement "$clean"
    expect "$(run)" 'demonstrated'
)

# Same-version tries count on either side of an omission, and a later version can answer it too.
mkdir -p "$scratch/answered/.kiln"
cp .kiln/{crew,vision}.md "$scratch/answered/.kiln/"
(
    cd "$scratch/answered"
    printf '\n- **P2. Greet by name.**\n' >> .kiln/vision.md
    echo Product > app
    run release app
    run open before checker claude product P1
    file before "$clean"
    run open limited checker claude product
    file limited '{"ran":"The greeting command.","found":[],"tried":[],"untried":[{"promise":"P1","reason":"Could not launch."},{"promise":"P2","reason":"Could not launch."},{"promise":"P10","reason":"Could not launch."}]}'
    run open after checker claude product P10
    file after "$clean"
    echo Changed >> app
    run open later checker claude product P2
    file later '{"ran":"The greeting command.","found":[{"kind":"promise","target":"P2","cases":["Give a name."],"observation":"It drops the name."}],"tried":[],"untried":[]}'
    echo Mended >> app
    run open repaired checker claude product later-1
    file repaired '{"ran":"The greeting command.","found":[],"tried":[{"finding":"later-1","result":"retried","cases":["held"],"reason":"It greeted by name."}],"untried":[]}'
    run open proof prover claude
    capture P1
    capture P2
    capture P10
    file proof '{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P2","result":"shown","observation":"Hello, Ada!"},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    [[ $(run) == demonstrated* ]] || { run; exit 1; }
)

# The first full look may carry a finding of the plan along. A later look at a repair is no full look.
mkdir -p "$scratch/carried/.kiln"
cp .kiln/{crew,vision}.md "$scratch/carried/.kiln/"
(
    cd "$scratch/carried"
    echo Product > app
    run release app
    printf '### M1. Greeting\n' > .kiln/plan.md
    run open shape checker claude plan
    file shape '{"ran":"The plan, by hand.","found":[{"kind":"promise","target":"P1","cases":["Read it."],"observation":"It greets nobody."}],"tried":[],"untried":[]}'
    run open repair checker claude M1 shape-1 P1
    file repair '{"ran":"The greeting command.","found":[],"tried":[{"finding":"shape-1","result":"retried","cases":["held"],"reason":"It greets."}],"untried":[]}'
    run open proof prover claude
    capture P1
    capture P10
    file proof '{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    expect "$(run)" 'No checker tried P10.'
    run open first checker claude M1 P10
    file first '{"ran":"A second run.","found":[{"kind":"promise","target":"P10","cases":["Run it twice."],"observation":"The name is gone."}],"tried":[],"untried":[]}'
    expect "$(run)" 'The finding first-1 still needs an answer.'
    echo Mended >> app
    run open again checker claude M1 first-1
    file again '{"ran":"A second run.","found":[],"tried":[{"finding":"first-1","result":"retried","cases":["held"],"reason":"The name stays."}],"untried":[]}'
    run open proof-2 prover claude
    capture P1
    capture P10
    file proof-2 '{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    [[ $(run) == demonstrated* ]]
)

# A finding of the plan that broke on the product belongs to that version: it closes with a change, and its replay is no full look.
mkdir -p "$scratch/broken/.kiln"
cp .kiln/{crew,vision}.md "$scratch/broken/.kiln/"
(
    cd "$scratch/broken"
    echo Product > app
    run release app
    printf '### M1. Greeting\n' > .kiln/plan.md
    run open shape checker claude plan
    file shape '{"ran":"The plan, by hand.","found":[{"kind":"promise","target":"P1","cases":["Read it."],"observation":"It greets nobody."}],"tried":[],"untried":[]}'
    retry() { printf '{"ran":"The greeting command.","found":[],"tried":[{"finding":"shape-1","result":"retried","cases":["%s"],"reason":"As seen."}],"untried":[]}' "$1"; }
    run open refused checker claude M1 shape-1 P1
    file refused "$(retry not_tried)"
    run open first checker claude M1 shape-1 P1
    file first "$(retry broke)"
    run open lucky checker claude M1 shape-1
    reject_file lucky 'product stayed the same' "$(retry held)"
    # 3.3.1 took such an answer and listed the finding as closed. Its ledger does not make that true.
    cp .kiln/facts.json .kiln/kept.json
    perl -MJSON::PP -0777 -i -ne 'my $facts = decode_json($_); my $look = decode_json(encode_json($facts->{answers}[-1]));
        @$look{qw(name closed)} = ("old", ["shape-1"]); $look->{answer}{tried}[0]{cases} = ["held"];
        push @{$facts->{answers}}, $look; print encode_json($facts)' .kiln/facts.json
    expect "$(refused open other checker claude M1 shape-1 shape-1)" 'no unassigned open finding'
    run open still-open checker claude M1 shape-1
    mv .kiln/kept.json .kiln/facts.json
    echo Mended >> app
    run open mended checker claude M1 shape-1
    file mended "$(retry held)"
    run open proof prover claude
    capture P1
    capture P10
    file proof '{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    expect "$(run)" 'No checker tried P10.'
    run open ten checker claude M1 P10
    file ten "$clean"
    [[ $(run) == demonstrated* ]]
)

# Two checks may share a milestone. Each covers only the promises it was given.
mkdir -p "$scratch/shared/.kiln"
cp .kiln/{crew,vision}.md "$scratch/shared/.kiln/"
(
    cd "$scratch/shared"
    echo Product > app
    run release app
    printf '### M1. Greeting\n' > .kiln/plan.md
    run open shape checker claude plan
    file shape "$clean"
    run open one checker claude M1 P1
    file one "$clean"
    run open proof prover claude
    capture P1
    capture P10
    file proof '{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    expect "$(run)" 'No checker tried P10.'
    run open ten checker claude M1 P10
    file ten "$clean"
    [[ $(run) == demonstrated* ]]
)

# A milestone look covers the promises it had at opening. A replay still checks the repair.
mkdir -p "$scratch/coverage/.kiln"
cp .kiln/{crew,vision}.md "$scratch/coverage/.kiln/"
(
    cd "$scratch/coverage"
    echo Product > app
    run release app
    printf '### M1. Greeting\n### M2. Saved name\n' > .kiln/plan.md
    cp .kiln/vision.md .kiln/both.md
    sed '/See it on a second run\./s/$/ Put off: later./' .kiln/both.md > .kiln/vision.md
    cp .kiln/vision.md .kiln/one.md
    sed '/Say hello\./s/$/ Put off: later./' .kiln/both.md > .kiln/ten.md
    run open shape checker claude plan
    file shape "$clean"
    run open first checker claude M1
    file first '{"ran":"The greeting command.","found":[{"kind":"promise","target":"P1","cases":["Run the command."],"observation":"The greeting is missing."}],"tried":[],"untried":[]}'
    echo Repaired >> app
    sed '/Say hello\./s/$/ Put off: later./' .kiln/one.md > .kiln/vision.md
    run open empty-scope checker claude M2
    cp .kiln/both.md .kiln/vision.md
    file empty-scope "$clean"
    run open repair checker claude M2 first-1
    file repair '{"ran":"The greeting command.","found":[],"tried":[{"finding":"first-1","result":"retried","cases":["held"],"reason":"The greeting is visible."}],"untried":[]}'
    run open proof prover claude
    capture P1
    capture P10
    file proof '{"directions":"Run it.","outcomes":[{"promise":"P1","result":"shown","observation":"Hello."},{"promise":"P10","result":"shown","observation":"The name survived."}]}'
    expect "$(run)" 'No checker tried P10.'
    cp .kiln/one.md .kiln/vision.md
    [[ $(run) == demonstrated* ]]
    cp .kiln/ten.md .kiln/vision.md
    run open limited checker claude M2
    file limited '{"ran":"The greeting command.","found":[],"tried":[],"untried":[{"promise":"P10","reason":"No second run was possible."}]}'
    cp .kiln/both.md .kiln/vision.md
    expect "$(run)" 'A checker still needs to try P10 in M2 on this version.'
    cp .kiln/ten.md .kiln/vision.md
    run open names checker claude M2
    file names "$clean"
    cp .kiln/both.md .kiln/vision.md
    [[ $(run) == demonstrated* ]]

    # Old milestone checks still count as looks. One fresh look can cover the active promises.
    perl -MJSON::PP -0777 -i -ne 'my $facts = decode_json($_); delete $_->{promises} for @{$facts->{answers}}; print encode_json($facts)' .kiln/facts.json
    expect "$(run)" 'A checker still needs to try P10 in M2 on this version.'
    run open current checker claude M2
    file current "$clean"
    [[ $(run) == demonstrated* ]]
)

# The first job reports unfamiliar promise markup and malformed deferral markers by name.
mkdir -p "$scratch/markup/.kiln"
cp .kiln/crew.md "$scratch/markup/.kiln/"
(
    cd "$scratch/markup"
    echo product > app
    run release app
    for line in '- **P2** Ana can count.' '- **P2.** Ana can count.' '* **P2: Count.**' \
        '- **P2a. Ana can count.**' '* P2. Ana can count.' 'P2. Ana can count.'; do
        printf 'Show: command\n## Promises\n- **P1. Hello.**\n%s\n' "$line" > .kiln/vision.md
        expect "$(refused open bad checker claude product)" "$line"
        [[ ! -e .kiln/jobs/bad.json ]]
    done
    for marker in '**Put off:** "later"' 'put off: "later"' '[Put off: "later"]' '— Put off: "later"'; do
        printf 'Show: command\n## Promises\n- **P1. Hello.**\n- **P2. Count.** %s\n' "$marker" > .kiln/vision.md
        expect "$(refused open bad checker claude product)" 'Write the deferral for P2 as plain Put off:'
    done
)

# Both checked-out submodule bytes and an uninitialized gitlink have a version.
mkdir -p "$scratch/module" "$scratch/host"
(
    git -C "$scratch/module" init -q
    echo source > "$scratch/module/code"
    git -C "$scratch/module" add code
    git -C "$scratch/module" -c user.name=Kiln -c user.email=kiln@example.invalid commit -qm module
    cd "$scratch/host"
    git init -q
    git -c protocol.file.allow=always submodule add -q "$scratch/module" vendor/lib
    mkdir .kiln
    cp "$scratch/build/.kiln/"{crew,vision}.md .kiln/
    before=$(run version)
    echo modified >> vendor/lib/code
    [[ $(run version) != "$before" ]]
    run open module-check checker claude product
    git -c protocol.file.allow=always submodule deinit -f vendor/lib
    expect "$(run list)" 'submodule '
    run version
)

# A product finding can be taken up by a current milestone after the old heading is removed.
mkdir -p "$scratch/recut/.kiln"
cp .kiln/{crew,vision}.md "$scratch/recut/.kiln/"
(
    cd "$scratch/recut"
    echo product > app
    run release app
    printf '### M1. Greeting\n' > .kiln/plan.md
    run open old-scope checker claude M1
    file old-scope '{"ran":"The greeting command.","found":[{"kind":"promise","target":"P1","cases":["Run the greeting."],"observation":"There was no greeting."}],"tried":[],"untried":[]}'
    printf '### M3. Greeting recut\n' > .kiln/plan.md
    echo repaired >> app
    run open current-scope checker claude M3 old-scope-1
    file current-scope '{"ran":"The greeting command.","found":[],"tried":[{"finding":"old-scope-1","result":"retried","cases":["held"],"reason":"The greeting now appears."}],"untried":[]}'
    expect "$(refused open closed checker claude M3 old-scope-1)" 'no unassigned open finding'
)

run release src/secrets.py
v1=$(run version)
run open first checker gpt product
echo 'synthetic' > .kiln/calls/first.brief.md
found='{"ran":"The greeting command.","found":[{"kind":"promise","target":"P1","cases":["A comma","A long name"],"observation":"It drops a part of the name."}],"tried":[],"untried":[]}'
echo "$found" > .kiln/mock.json
expect "$(OPENAI_API_KEY=probe CODEX_ACCESS_TOKEN=probe run call first gpt unavailable medium read-only first)" 'Retrying once'
[[ $(cat .kiln/calls/first.exit) == 0 ]]
[[ $(grep -c 'thread.started' .kiln/calls/first.jsonl) == 2 ]]
expect "$(cat .kiln/facts.json)" 'first-1'

replay() { printf '{"ran":"The greeting command.","found":[],"tried":[{"finding":"%s","result":"retried","cases":[%s],"reason":"Observed each case."}],"untried":[]}\n' "$1" "$2"; }
run open wrong checker claude product first-1
reject_file wrong 'no open finding' "$(replay typo '"held","held"')"
reject_file wrong 'every case' "$(replay first-1 '"held"')"
reject_file wrong 'product stayed the same' "$(replay first-1 '"held","held"')"
reject_file wrong 'no answer' "$clean"

run open format checker claude product
for line in '### Found:' '1. Found:' '> Found:' 'Gefunden verloren' '| P1 | failed |'; do
    reject_file format 'one JSON object' "$line"
done
reject_file format 'missing tried' '{"ran":"The greeting command.","found":[]}'
reject_file format 'does not list P2' "${found/P1/P2}"
reject_file format 'unknown field' '{"ran":"The greeting command.","found":[],"tried":[],"untried":[],"note":"Finding P1"}'
file format "$clean"

run open stale checker claude product
printf 'A partial repair.\n' > src/secrets.py
[[ $(run version) != "$v1" ]]
reject_file stale 'product changed' "$clean"
run open half checker claude product first-1
file half "$(replay first-1 '"held","broke"')"

both='{"outcomes":[{"promise":"P1","result":"shown","observation":"Greeting appears."},{"promise":"P10","result":"shown","observation":"Name survives."}],"directions":"Run the command twice."}'
run open half-proof prover claude
reject_file half-proof 'P1.txt is missing' "$both"
capture P1
capture P10
reject_file half-proof 'No outcome for P10' '{"outcomes":[{"promise":"P1","result":"shown","observation":"Greeting appears."}],"directions":"Run the command."}'
file half-proof "$both"
expect "$(run)" 'finding first-1 still needs an answer'

printf 'Full repair.\n' > src/secrets.py
expect "$(run)" 'different product version'
run open fixed checker claude product first-1
file fixed "$(replay first-1 '"held","held"')"
expect "$(refused open closed checker claude product first-1)" 'no unassigned open finding'
run open proof prover claude
reject_file proof 'P1.txt is missing' "$both"
test -s .kiln/past/proof-1/P1.txt
capture P1
capture P10
failed=${both/\"P10\",\"result\":\"shown\"/\"P10\",\"result\":\"failed\"}
file proof "$failed"
expect "$(run)" 'P10 failed'
sed -i 's/See it on a second run\./See it on a second run. Put off: "after this release"/' .kiln/vision.md
expect "$(run)" 'demonstrated'
expect "$(run)" 'P10: put off'
expect "$(run)" "builder's own family"
cp .kiln/vision.md .kiln/kept-vision
sed -i '/^-[[:space:]]\+\*\*P10\./,+1d' .kiln/vision.md
expect "$(run)" 'P10 is off the page. An earlier outcome was failed.'
mv .kiln/kept-vision .kiln/vision.md
run open new-proof prover claude
capture P1
capture P10
file new-proof "$both"
expect "$(run)" 'A later prover reported it shown'

# A later checker can leave a finding at the same version. Its observation and reason travel together.
run open limited checker claude product
file limited '{"ran":"The greeting command.","found":[{"kind":"harm","target":"Extra detail","cases":["Use the verbose switch."],"observation":"Verbose mode omits the greeting timestamp."}],"tried":[],"untried":[]}'
run open accept-limit checker claude product limited-1
file accept-limit '{"ran":"The greeting command.","found":[],"tried":[{"finding":"limited-1","result":"set_aside","cases":[],"reason":"The agreed output contains the greeting only."}],"untried":[]}'
handover=$(run)
[[ ${handover%%$'\n'*} == demonstrated ]]
expect "$handover" 'Finding limited-1 set aside. Verbose mode omits the greeting timestamp.'
expect "$handover" 'The agreed output contains the greeting only.'

# Undeclared files are disclosed regardless of when they appeared, without changing the version.
v2=$(run version)
printf 'Runtime data.\n' > coffee.csv
printf 'Undeclared product code.\n' > src/extra.py
mkdir __pycache__ .kiln-old-2
echo old > .kiln-old-2/state
handover=$(run)
[[ ${handover%%$'\n'*} == demonstrated ]]
expect "$handover" 'Unlisted files outside the release: "coffee.csv", "src/extra.py".'
mkdir package-files
touch package-files/{a,b,c}
expect "$(run)" '"package-files/" (3 files)'
rm package-files/{a,b,c}
rmdir package-files
printf 'Changed runtime data.\n' > coffee.csv
printf 'Changed undeclared product code.\n' > src/extra.py
[[ $(run version) == "$v2" ]]
[[ $(run) == "$handover" ]]
chmod 500 .kiln
[[ $(run version) == "$v2" ]]
chmod 700 .kiln
chmod 000 src
expect "$(refused version)" 'Could not read product directory src'
chmod 700 src
git init -q
printf "The person's own files: notes.txt\n" > .kiln/status.md
echo 'The person’s file' > notes.txt
git add -f .kiln-old-2/state src/secrets.py notes.txt
printf 'MOCK=sample\n' > .env.example
printf 'save-exact=true\n' > .npmrc
git add -f .env.example .npmrc
[[ $(run version) == "$v2" ]]
handover=$(run)
[[ ${handover%%$'\n'*} == demonstrated ]]
expect "$handover" 'Unlisted files outside the release: "coffee.csv", "src/extra.py".'
expect "$handover" 'Tracked files outside the release:'
expect "$handover" '".env.example"'
expect "$handover" '".npmrc"'
echo 'Further notes' >> notes.txt
[[ $(run version) == "$v2" ]]
mv .kiln-old-2 .kiln-old-3
[[ $(run version) == "$v2" ]]

# An unsuccessful Git read must not let a release declaration substitute for the index.
mkdir -p "$scratch/broken-git"
real_git=$(command -v git)
cat > "$scratch/broken-git/git" <<'CLI'
#!/usr/bin/env bash
case " $* " in
    *' --recurse-submodules '*) kind=tracked ;;
    *' --stage '*) kind=index ;;
    *' --others '*) kind=unlisted ;;
    *) kind= ;;
esac
if [[ $kind == "$BROKEN_GIT_READ" ]]; then
    printf 'src/secrets.py\0'
    printf 'Git fixture: %s read failed\n' "$kind" >&2
    exit 128
fi
exec "$REAL_GIT" "$@"
CLI
chmod +x "$scratch/broken-git/git"
broken_path="$scratch/broken-git:$PATH"
expect "$(REAL_GIT=$real_git BROKEN_GIT_READ=tracked PATH=$broken_path refused open git-failure checker claude product)" 'Git could not list tracked files.'
test ! -e .kiln/jobs/git-failure.json
expect "$(REAL_GIT=$real_git BROKEN_GIT_READ=index PATH=$broken_path refused version)" 'Git could not list index entries.'
old_release=$(cat .kiln/product.json)
expect "$(REAL_GIT=$real_git BROKEN_GIT_READ=unlisted PATH=$broken_path refused release src/extra.py)" 'Git could not list unlisted files.'
[[ $(cat .kiln/product.json) == "$old_release" ]]
result=$(REAL_GIT=$real_git BROKEN_GIT_READ=unlisted PATH=$broken_path run 2>&1)
expect "$result" 'Git fixture: unlisted read failed'
expect "$result" $'built, not demonstrated\nGit could not list unlisted files.'

run open missing-product checker claude product
mv src/secrets.py "$scratch/saved-source"
expect "$(run list)" 'missing "src/secrets.py"'
reject_file missing-product 'There are no product files in the release' "$clean"
[[ $(run) == $'built, not demonstrated\nThere are no product files in the release.'* ]]
mv "$scratch/saved-source" src/secrets.py
printf 'changed evidence\n' >> .kiln/proof/P1.txt
expect "$(run)" 'P1.txt changed after capture'
printf 'Hello, Ada!\n' > .kiln/proof/P1.txt
sed -i 's/Greet the person/Greet the group/' .kiln/vision.md
expect "$(run)" 'changed promise a new ID'
sed -i 's/Greet the group/Greet the person/' .kiln/vision.md

run open interrupted checker gpt product
echo 'synthetic' > .kiln/calls/interrupted.brief.md
expect "$(BREAK_LINK=1 refused call interrupted gpt default medium read-only interrupted)" $'Resume the Codex call with thread 12345678-abcd-abcd-abcd-1234567890ab.\nReconnecting... waiting for network (mock failure)'
[[ $(cat .kiln/calls/interrupted.exit) == 1 ]]
echo "$clean" > .kiln/mock.json
echo 'synthetic' > .kiln/calls/resume.brief.md
run call resume gpt default medium read-only interrupted 12345678-abcd-abcd-abcd-1234567890ab
test "$(cat .kiln/calls/resume.exit)" = '0'
echo 'synthetic' > .kiln/calls/login.brief.md
expect "$(LOGIN_RESULT='Logged in with an API key' refused call login gpt default medium read-only -)" 'must be signed in'
echo 'synthetic' > .kiln/calls/offline.brief.md
offline=$'The Codex call failed.\nworkspace routing discovery failed'
[[ $(FAIL_ROUTE=1 refused call offline gpt gpt-probe medium read-only -) == "$offline" ]]
[[ $(grep -c 'thread.started' .kiln/calls/offline.jsonl) == 1 ]]
[[ $(cat .kiln/calls/offline.exit) == 1 ]]
echo 'synthetic' > .kiln/calls/default-refused.brief.md
expect "$(FAIL_ROUTE=1 refused call default-refused gpt unavailable medium read-only -)" 'Retrying once'
[[ $(cat .kiln/calls/default-refused.reason) == "$offline" ]]
[[ $(grep -c 'thread.started' .kiln/calls/default-refused.jsonl) == 2 ]]
[[ $(cat .kiln/calls/default-refused.exit) == 1 ]]
echo 'synthetic' > .kiln/calls/agy-error.brief.md
[[ $(FAIL_PLAN=1 refused call agy-error antigravity gemini-probe medium read-only -) == $'Check the network and the Antigravity sign-in.\nplan model not specified' ]]
echo 'synthetic' > .kiln/calls/signal.brief.md
expect "$(INTERRUPT=1 refused call signal gpt default medium read-only -)" 'stopped (exit 130)'
diff -u <(printf '130\n') .kiln/calls/signal.exit
echo 'synthetic' > .kiln/calls/claude-outside.brief.md
expect "$(refused call claude-outside claude default medium read-only -)" 'Claude workers file answers from their session'
test ! -e .kiln/calls/claude-outside.exit
mkdir "$scratch/no-install"
for tool in bash perl dirname cat; do ln -s "$(command -v "$tool")" "$scratch/no-install/$tool"; done
expect "$(PATH="$scratch/no-install" refused list)" 'This checkout needs Git to list tracked files.'
(
    cd "$scratch/names"
    expect "$(PATH="$scratch/no-install" run list)" '"coût.sh"'
)
echo 'synthetic' > .kiln/calls/missing-cli.brief.md
expect "$(PATH="$scratch/no-install" refused call missing-cli antigravity default medium read-only -)" 'agy is not installed.'
diff -u <(printf '1\n') .kiln/calls/missing-cli.exit

echo 'Show: screen' > .kiln/screen
sed -i 's/Show: command/Show: screen/' .kiln/vision.md
run open screen-proof prover claude
printf '\211PNG\r\n\032\nimage' > .kiln/proof/P1.png
shown='{"outcomes":[{"promise":"P1","result":"shown","observation":"The greeting is visible."}],"directions":"Open the page."}'
reject_file screen-proof 'film.mp4 is missing' "$shown"
printf '\0\0\0\030ftypfilm' > .kiln/proof/film.mp4
file screen-proof "$shown"
expect "$(run)" 'No other family watched'
run no-witness 'The other family is offline.'
expect "$(run)" 'No witness. The other family is offline.'
expect "$(refused open same witness claude)" 'Another family'
run open first-watch witness antigravity
echo '{"outcomes":[{"promise":"P1","moment":"unseen","observation":"The greeting was obscured."}]}' > .kiln/mock.json
echo 'synthetic' > .kiln/calls/first-watch.brief.md
expect "$(run call first-watch antigravity unavailable medium read-only first-watch)" 'Retrying once'
[[ $(cat .kiln/calls/first-watch.exit) == 0 ]]
expect "$(run)" 'The witness did not see P1.'
run open screen-retake prover claude
printf '\211PNG\r\n\032\nretake' > .kiln/proof/P1.png
printf '\0\0\0\030ftypretake' > .kiln/proof/film.mp4
file screen-retake "$shown"
run no-witness 'The other family is offline.'
expect "$(run)" 'The witness did not see P1.'
run open watch witness antigravity
echo '{"outcomes":[{"promise":"P1","moment":"0:02","observation":"It is visible."}]}' > .kiln/mock.json
echo 'synthetic' > .kiln/calls/watch.brief.md
GEMINI_API_KEY=probe run call watch antigravity gemini-probe medium read-only watch
expect "$(run)" 'Watched by antigravity'
expect "$(run)" 'P1 was unseen. The greeting was obscured. A later witness reported it seen at 0:02.'
before=$(run)
mv .kiln/calls/watch.jsonl .kiln/calls/watch-kept.jsonl
[[ $(HOME="$scratch/no-home" CODEX_HOME="$scratch/no-history" run) == "$before" ]]

sed -i 's/Show: screen/Show: command/' .kiln/vision.md
capture P1
expect "$(run)" 'Seal P1.txt in a new proof for P1.'
sed -i 's/Show: command/Show: screen/' .kiln/vision.md

run open obscured witness antigravity
echo '{"outcomes":[{"promise":"P1","moment":"unseen","observation":"The greeting was obscured."}]}' > .kiln/mock.json
echo 'synthetic' > .kiln/calls/obscured.brief.md
run call obscured antigravity gemini-probe medium read-only obscured
expect "$(run)" 'The witness did not see P1.'
echo 'A different product.' >> src/secrets.py
run open changed-check checker claude product
file changed-check "$clean"
run open changed-screen prover claude
printf '\211PNG\r\n\032\nchanged' > .kiln/proof/P1.png
printf '\0\0\0\030ftypchanged' > .kiln/proof/film.mp4
file changed-screen "$shown"
run no-witness 'The other family is still offline.'
[[ $(run) == $'demonstrated\nNo witness. The other family is still offline.'* ]]

printf '### M1. Greeting\n### M2. Names\n' > .kiln/plan.md
expect "$(run)" 'No checker reviewed plan'
run open plan checker claude plan
file plan "$clean"
expect "$(run)" 'No checker reviewed M1'
run open first-milestone checker claude M1
file first-milestone "$clean"
expect "$(run)" 'No checker reviewed M2'
bash "$repo/tests/stop.sh" "$gate"
if [[ -n "$kept" ]]; then
    real=${KILN_REAL_RUNS:-$(dirname "$kept")/gate-real-answers}
    node "$repo/tests/gate-archives.mjs" "$kept" "$real"
fi
