#!/usr/bin/env bash
# Runs a command in src/ without showing its output: logs here can be read by everyone. Only results are printed.
# quiet.sh "name" command...
set -uo pipefail
name=$1; shift; log=$RUNNER_TEMP/quiet.log; from=$SECONDS
(cd src && "$@") > "$log" 2>&1; rc=$?
tidy() { sed -E 's#[^ ]*/([^/ ]+)#\1#g; s/[Cc]afe[Pp]ilot/App/g' | cut -c1-200; }
grep -E '^(ok  |FAIL)|^(Passed|Failed)!|^ *Failed ' "$log" | tidy
[ $rc -eq 0 ] || grep -oE '(error|warning) [A-Z]+[0-9]+' "$log" | sort | uniq -c | grep error
echo "$name: $([ $rc -eq 0 ] && echo good || echo "failed, code $rc") after $((SECONDS - from)) s"
exit $rc
