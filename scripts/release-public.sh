#!/usr/bin/env bash
# Release gate for the standalone dsh-browser repository.
# Validates both packages from a clean worktree, then publishes them in order:
# @hy-sde-org/dsh-browser first, then @hy-sde-org/dsh-tool-browser.
#
# Usage:
#   bash scripts/release-public.sh --check
#   bash scripts/release-public.sh --publish
set -euo pipefail

mode="${1:---check}"
if [[ "$mode" != "--check" && "$mode" != "--publish" ]]; then
  echo "usage: release-public.sh [--check|--publish]" >&2
  exit 2
fi

registry="https://registry.npmjs.org/"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "release refused: not inside a git worktree" >&2
  exit 1
fi
if [[ -n "$(git status --porcelain)" ]]; then
  echo "release refused: git worktree is not clean" >&2
  exit 1
fi

packages=(
  "packages/browser/browser @hy-sde-org/dsh-browser"
  "packages/browser/tool-browser @hy-sde-org/dsh-tool-browser"
)
for entry in "${packages[@]}"; do
  read -r dir expected <<<"$entry"
  if [[ ! -f "$dir/package.json" || ! -f "$dir/LICENSE" ]]; then
    echo "release refused: $dir/package.json and $dir/LICENSE are required" >&2
    exit 1
  fi
  actual="$(node -p "require('./$dir/package.json').name")"
  if [[ "$actual" != "$expected" ]]; then
    echo "release refused: unexpected package name $actual in $dir (expected $expected)" >&2
    exit 1
  fi
done

echo "Validating dsh-browser packages from commit $(git rev-parse HEAD)"
pnpm install --frozen-lockfile
pnpm check
pnpm test
pnpm build

rm -rf .pack
mkdir -p .pack
for entry in "${packages[@]}"; do
  read -r dir expected <<<"$entry"
  (cd "$dir" && pnpm pack --pack-destination "$root/.pack")
done
echo "packed both packages into .pack/"

if [[ "$mode" == "--check" ]]; then
  echo "dsh-browser packages are ready for public npm publish"
  exit 0
fi

if ! npm whoami --registry "$registry" >/dev/null 2>&1; then
  echo "release refused: run npm login for $registry first" >&2
  exit 1
fi

for entry in "${packages[@]}"; do
  read -r dir package_name <<<"$entry"
  version="$(node -p "require('./$dir/package.json').version")"
  package_ref="$package_name@$version"
  set +e
  view_output="$(npm view "$package_ref" version --json --registry "$registry" 2>&1)"
  view_status=$?
  set -e
  if [[ "$view_status" -eq 0 ]]; then
    echo "release refused: $package_ref already exists on npm" >&2
    exit 1
  fi
  if [[ "$view_output" != *"E404"* ]]; then
    echo "release refused: could not prove $package_ref is absent from npm" >&2
    echo "$view_output" >&2
    exit 1
  fi
  printf 'Publish %s to %s? [y/N] ' "$package_ref" "$registry"
  read -r answer
  if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
    echo "publish cancelled"
    exit 1
  fi
  # pnpm rewrites workspace:^ specs to published ranges; npm would leak them.
  (cd "$dir" && pnpm publish --access public --registry "$registry" --no-git-checks)
  echo "published $package_ref"
done
