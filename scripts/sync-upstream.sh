#!/usr/bin/env bash

set -eu -o pipefail

readonly vt100_suffix="\033[00m"

if [ "${1-}" != "handle-submodule" ]; then
  self="$(readlink -f "$0")"
  git submodule foreach "${self}" handle-submodule
  exit 0
fi

# Available in submodule foreach: $name, $sm_path, $displaypath, $sha1, $toplevel
function log_fatal() {
  local message=$1
  local exit_code="${2:-1}"

  echo -e "\033[31m${message}${vt100_suffix}"
  exit "${exit_code}"
}

function log_info() {
  local message=$1

  echo -e "\033[32${message}${vt100_suffix}"
}

git remote remove upstream 2>/dev/null || true

if ! upstream_url="$(git remote get-url origin | sed 's/.*\(\/smart-garden-gateway.*\)/https:\/\/github.com\/husqvarnagroup\1/g')"; then
  log_fatal "Failed to derive upstream URL from mirror URL ($(git remote get-url origin))"
fi

echo "Adding URL ${upstream_url} as remote upstream"
git remote add --tags --fetch upstream "${upstream_url}" || log_fatal "Failed to set upstream"
