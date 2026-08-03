#!/usr/bin/env bash
set -euo pipefail

persistent_dir="/workspaces/.codex-auth"
codex_dir="${HOME}/.codex"

umask 077
mkdir -p "${persistent_dir}" "${codex_dir}"

# Preserve an existing login when this script is run before the first rebuild.
if [[ -f "${codex_dir}/auth.json" && ! -L "${codex_dir}/auth.json" && ! -f "${persistent_dir}/auth.json" ]]; then
  install -m 600 "${codex_dir}/auth.json" "${persistent_dir}/auth.json"
fi

ln -sfn "${persistent_dir}/auth.json" "${codex_dir}/auth.json"
