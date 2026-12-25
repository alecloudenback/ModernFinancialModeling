#!/usr/bin/env bash
# Release a new version: tag main, build both print PDFs from that tag, and
# publish them as a GitHub release with generated notes.
# Usage: _scripts/release.sh v1.1.0
set -euo pipefail
cd "$(dirname "$0")/.."

die() { echo "release: $*" >&2; exit 1; }

tag="${1:-}"
[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "usage: _scripts/release.sh vX.Y.Z"

# The PDFs must be built from exactly the commit that gets tagged.
git fetch --quiet --tags origin
[[ "$(git branch --show-current)" == main ]] || die "switch to main first"
[[ -z "$(git status --porcelain --untracked-files=no)" ]] || die "commit or stash your changes first"
[[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || die "main does not match origin/main; pull or push first"
if git rev-parse --quiet --verify "refs/tags/$tag" >/dev/null; then die "tag $tag already exists"; fi

# Tag before building so the copyright pages name this version. Until the tag
# is pushed, any failure removes it again.
git tag "$tag"
pushed=no
cleanup() {
  if [[ $pushed == no ]]; then
    git tag -d "$tag" >/dev/null && echo "release: removed local tag $tag" >&2
  fi
}
trap cleanup EXIT

_scripts/build-print.sh

pdfs=(_print/Modern-Financial-Modeling.pdf _print/Modern-Financial-Modeling-Special-Edition.pdf)
for pdf in "${pdfs[@]}"; do
  pdftotext -l 4 "$pdf" - | tr '\n' ' ' | grep -q "produced from version ${tag#v} " ||
    die "$pdf does not name version ${tag#v} on its copyright page"
done

git push --quiet origin "refs/tags/$tag"
pushed=yes
gh release create "$tag" --verify-tag --title "$tag" --generate-notes "${pdfs[@]}" ||
  die "tag $tag is pushed but the release failed; rerun: gh release create $tag --verify-tag --title $tag --generate-notes ${pdfs[*]}"
