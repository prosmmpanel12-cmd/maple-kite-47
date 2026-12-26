#!/usr/bin/env bash
# Gets the source with a read-only token that can see exactly one private repository. Its name never appears in the log.
set -euo pipefail
[ -n "${SRC_TOKEN:-}" ] || { echo "The secret SRC_TOKEN is missing (Settings, Secrets and variables, Actions)."; exit 1; }
list=$(curl -fsS -H "Authorization: Bearer $SRC_TOKEN" "https://api.github.com/user/repos?visibility=private&per_page=10" | jq -r '.[].full_name') || { echo "GitHub refused the token. It may be wrong or expired."; exit 1; }
[ -n "$list" ] && [ "$(echo "$list" | wc -l)" -eq 1 ] || { echo "The token must be able to see exactly one private repository."; exit 1; }
echo "::add-mask::$list"; echo "::add-mask::${list#*/}"
export GIT_TERMINAL_PROMPT=0
git -c http.extraheader="Authorization: Basic $(printf 'x-access-token:%s' "$SRC_TOKEN" | base64 | tr -d '\n')" clone -q --depth 1 "https://github.com/$list.git" src 2> "$RUNNER_TEMP/clone.log" || { echo "The source could not be fetched."; exit 1; }
echo "Source is here."
