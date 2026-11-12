#!/usr/bin/env bash
set -euo pipefail
ledger_project_root="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd -- "$ledger_project_root"
if git rev-parse --git-dir >/dev/null 2>&1; then
  printf '%s\n' 'This folder already belongs to a Git repository; keep its history and integrate the package there.' >&2
  exit 1
fi
if [ ! -f ledger-malta-history.bundle ]; then
  printf '%s\n' 'The history bundle is included in the downloadable project package. Use that copy for a fresh Git restore.' >&2
  exit 1
fi
git init --initial-branch=main
git bundle verify ./ledger-malta-history.bundle
git fetch --no-tags ./ledger-malta-history.bundle main
git reset --mixed FETCH_HEAD
printf '%s\n' 'Restored main and its history; working files were preserved. Configure your own private remote when ready.'
