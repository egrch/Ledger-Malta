#!/usr/bin/env bash
set -euo pipefail
ledger_root="$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd -- "$ledger_root"
command -v opencode >/dev/null || { printf '%s\n' 'Install OpenCode v2 before continuing.' >&2; exit 1; }
command -v ollama >/dev/null || { printf '%s\n' 'Install and start Ollama before continuing.' >&2; exit 1; }
if ! ollama show qwen3.5:4b >/dev/null 2>&1; then
  printf '%s\n' 'First download the base model: ollama pull qwen3.5:4b' >&2
  exit 1
fi
# Reuses downloaded weights; does not replace the base model or global config.
ollama create ledger-qwen3.5:4b -f .opencode/Modelfile
python3 scripts/check-opencode.py
printf '%s\n' 'Setup verified. Run opencode from this project folder and start a new session.'
