#!/usr/bin/env bash
set -euo pipefail
publisher=${1:?publish script}
assets=${2:?asset directory}
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
repo=$work/source
state=$work/state
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
git init -q -b main "$repo"
echo first >"$repo/example"
git -C "$repo" add example
git -C "$repo" commit -qm first
publish() { bash "$publisher" "$state" "$1" "$assets"; }
publish "$repo"
first=$(readlink "$state/current")
test -f "$first/flakes/files.html"
test -f "$first/flakes/file/example.html"
test -f "$first/flakes/commit/$(git -C "$repo" rev-parse HEAD).html"
grep -q 'flakes/log.html' "$first/index.html"
echo second >>"$repo/example"
git -C "$repo" commit -qam second
publish "$repo"
second=$(readlink "$state/current")
test "$first" != "$second"
grep -q '+second' "$second/flakes/commit/$(git -C "$repo" rev-parse HEAD).html"
test -z "$(find "$second" -name .git -o -name objects -o -name config)"
if publish "$work/missing"; then exit 1; fi
test "$(readlink "$state/current")" = "$second"
# Fail generation after a successful fetch.
mkdir "$work/bin"
printf '#!/bin/sh\nexit 1\n' >"$work/bin/stagit"
chmod +x "$work/bin/stagit"
if PATH="$work/bin:$PATH" publish "$repo"; then exit 1; fi
test "$(readlink "$state/current")" = "$second"
grep -q second "$state/current/flakes/log.html"
