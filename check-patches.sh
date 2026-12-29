#!/usr/bin/env bash
# Checks that both patch scripts work on a SiYuan release, without changing this repo.
#
#   ./check-patches.sh            newest stable release
#   ./check-patches.sh v3.9.1     a specific release
#   ./check-patches.sh --latest   only print the newest stable release
#
# On GitHub Actions it also outputs "version" and "package_manager".
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
stable_tags() {
  git ls-remote --tags --refs "https://github.com/siyuan-note/$1.git" |
    sed 's#.*refs/tags/##' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort
}

version=${1:-}
if [[ -z $version || $version == --latest ]]; then
  # The Android repo can be tagged later than the main one, so take the newest version both have.
  version=$(comm -12 <(stable_tags siyuan) <(stable_tags siyuan-android) | sort -V | tail -n 1)
  if [[ ${1:-} == --latest ]]; then
    [[ -n $version ]] || { echo "Could not look up the newest release" >&2; exit 1; }
    echo "$version"
    exit 0
  fi
fi
[[ $version =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || { echo "Not a SiYuan version: '$version'" >&2; exit 1; }
echo "Checking the patches against SiYuan $version"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0
for project in siyuan siyuan-android; do
  git -c advice.detachedHead=false clone -q --depth 1 --branch "$version" \
    "https://github.com/siyuan-note/$project.git" "$work/$project"
  echo "== $project.sh"
  bash "$here/patches/$project.sh" "$work/$project" || failed=1
done
[[ $failed == 0 ]] || exit 1

package_manager=$(sed -n 's/^ *"packageManager": *"\([^"+]*\).*/\1/p' "$work/siyuan/app/package.json")
[[ $package_manager == pnpm@* ]] || { echo "Could not read the pnpm version" >&2; exit 1; }
if [[ -n ${GITHUB_OUTPUT:-} ]]; then
  printf 'version=%s\npackage_manager=%s\n' "$version" "$package_manager" >> "$GITHUB_OUTPUT"
fi
