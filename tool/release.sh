#!/usr/bin/env bash
# Creates the GitHub release of the version in pubspec.yaml, with its notes from
# CHANGELOG.md. Does nothing when that version is released already. CI runs it
# on main after the tests.
set -euo pipefail
cd "$(dirname "$0")/.."

version=$(sed -n 's/^version: *//p' pubspec.yaml)
tag="v$version"
if gh release view "$tag" >/dev/null 2>&1; then
  echo "$tag is released already."
  exit 0
fi

notes=$(tool/release_notes.sh "$version")
if [ -z "$notes" ]; then
  echo "::error file=CHANGELOG.md::CHANGELOG.md has no section for $version."
  exit 1
fi

links="[pub.dev](https://pub.dev/packages/amountly/versions/$version)"
links+=" · [Live demo](https://sureiamdiamond.github.io/amountly/)"
commit=$(git rev-parse -q --verify "$tag^{commit}" || echo "$GITHUB_SHA")
if previous=$(git describe --tags --abbrev=0 "$commit^" 2>/dev/null); then
  compare="https://github.com/$GITHUB_REPOSITORY/compare/$previous...$tag"
  links+=" · [All changes since $previous]($compare)"
fi

# An existing tag stays where it is; a new one goes on the tested commit.
options=(--title "$tag" --target "$GITHUB_SHA")
if [[ $version == *-* ]]; then options+=(--prerelease); fi
gh release create "$tag" "${options[@]}" --notes "$notes

$links"
