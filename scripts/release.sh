#!/bin/bash
# Usage: scripts/release.sh <patch|minor|major|X.Y.Z>
# Bumps VERSION, moves the Unreleased changelog entries under the new version, and opens a
# release PR. Merging it tags vX.Y.Z and publishes the GitHub release (.github/workflows/release.yml).
set -euo pipefail
cd "$(dirname "$0")/.."
die() { echo "release: $*" >&2; exit 1; }
[ $# -eq 1 ] || die "usage: scripts/release.sh <patch|minor|major|X.Y.Z>"
[ "$(git branch --show-current)" = main ] || die "run from main"
if ! git diff --quiet || ! git diff --cached --quiet; then die "commit or stash your changes first"; fi
git pull -q --ff-only

cur="$(cat VERSION)"
IFS=. read -r major minor patch <<< "$cur"
case "$1" in
  patch) new="$major.$minor.$((patch + 1))" ;;
  minor) new="$major.$((minor + 1)).0" ;;
  major) new="$((major + 1)).0.0" ;;
  *) echo "$1" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || die "not a version: $1"; new="$1" ;;
esac
git ls-remote --exit-code --tags origin "v$new" >/dev/null && die "v$new already exists"

notes="$(awk '/^## Unreleased$/{f=1;next} /^## /{f=0} f' CHANGELOG.md | grep -v '^[[:space:]]*$' || true)"
[ -n "$notes" ] || die "nothing under '## Unreleased' in CHANGELOG.md"

git checkout -q -b "release/v$new"
echo "$new" > VERSION
awk -v v="$new" '{print} /^## Unreleased$/{print "\n## " v}' CHANGELOG.md > CHANGELOG.md.tmp
mv CHANGELOG.md.tmp CHANGELOG.md
git commit -q -am "Release v$new"
git push -q -u origin "release/v$new"
gh pr create --base main --title "Release v$new" --body "$(printf 'v%s -> v%s\n\n%s\n' "$cur" "$new" "$notes")"
git checkout -q main
echo "Merge that PR to publish v$new."
