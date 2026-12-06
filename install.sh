#!/usr/bin/env bash
set -euo pipefail
repo=${DONUT_REPO:-https://github.com/NotIND/donut-manager-v27.git}
root=${DONUT_DIR:-$HOME/donut-manager}
if [[ -n ${TERMUX_VERSION:-} || ${PREFIX:-} == *com.termux* ]]; then
  pkg install -y git curl nodejs-lts coreutils openssl-tool
else
  if [[ $(id -u) == 0 ]]; then elevate=(); else elevate=(sudo); fi
  "${elevate[@]}" apt-get update
  "${elevate[@]}" apt-get install -y git curl ca-certificates openssl xz-utils coreutils
fi
if [[ -d "$root/.git" ]]; then
  if [[ $(git -C "$root" remote get-url origin | tr '[:upper:]' '[:lower:]') != $(printf '%s' "$repo" | tr '[:upper:]' '[:lower:]') ]]; then echo 'Unexpected Git origin; inspect manually.'; exit 1; fi
  git -C "$root" pull --ff-only
elif [[ -e "$root" ]]; then echo "$root exists and is not a Git checkout. Back it up or rename it first."; exit 1
else git clone "$repo" "$root"; fi
cd "$root"
exec bash start.sh "$@"
