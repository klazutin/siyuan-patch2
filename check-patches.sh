#!/usr/bin/env bash
# Checks that both patch scripts work on a SiYuan release, without changing this repo.
#
#   ./check-patches.sh            newest stable release
#   ./check-patches.sh v3.9.1     a specific release
#
# On GitHub Actions it also outputs "version" and "package_manager".
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
version=${1:-}
if [[ -z $version ]]; then
  version=$(git ls-remote --tags --refs https://github.com/siyuan-note/siyuan.git |
    sed 's#.*refs/tags/##' | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)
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
