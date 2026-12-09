#!/usr/bin/env bash
set -euo pipefail

host=$1
nix run .#build -- "$host"

# Keep one result per desktop after the ephemeral runner cleans its workspace.
if [[ $GITHUB_REF == refs/heads/main && -n ${HARMONIA_GC_ROOTS:-} ]]; then
  ln -sfnT "$(realpath -e result)" "$HARMONIA_GC_ROOTS/$host"
fi
