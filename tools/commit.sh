#!/bin/bash
# tools/commit.sh "message" path...   commits exactly these files or folders as they lie in the folder now, on top of the last commit.
# Several people commit here. A plain "git add; git commit" can take back what somebody else committed a moment ago; this cannot.
cd "$(dirname "$0")/.."; msg="$1"; shift; [ $# -gt 0 ] || { echo "name the files"; exit 2; }
exec 9>build/commit.lock; flock 9 2>/dev/null
idx="$PWD/build/commit.index.$$"; trap 'rm -f "$idx"' EXIT
old=$(git rev-parse HEAD); GIT_INDEX_FILE="$idx" git read-tree HEAD || exit 1
GIT_INDEX_FILE="$idx" git -c core.safecrlf=false add -A -- "$@" || exit 1
tree=$(GIT_INDEX_FILE="$idx" git write-tree) || exit 1
[ "$tree" = "$(git rev-parse HEAD^{tree})" ] && { echo "nothing new in these files"; exit 0; }
new=$(printf '%s\n\nCo-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>\n' "$msg" | git commit-tree "$tree" -p "$old") || exit 1
git update-ref refs/heads/$(git symbolic-ref --short HEAD) "$new" "$old" || { echo "somebody committed at the same moment, run it again"; exit 1; }
git read-tree --reset HEAD # nobody stages anything here, so the shared index always follows the last commit
git show --stat --format='%h %s' HEAD | (head -1; tail -1); gone=$(git show --name-status --format= HEAD | grep -c '^D'); [ "$gone" = 0 ] || echo "NOTE: $gone files deleted"
