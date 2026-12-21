#!/usr/bin/env bash
# Install safe-run (the memory-limit wrapper for heavy runs) into ~/.local/bin, so
# every agent and helper on this computer can use it. Safe to run again: it replaces
# the copy there with this repository's scripts/safe-run and then checks that a small
# run passes and an oversized one is stopped.
#
#   bash scripts/install-safe-run.sh            install and check
#   SAFE_RUN_BIN=/some/dir bash scripts/...     install somewhere else (tests use this)
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="${SAFE_RUN_BIN:-$HOME/.local/bin}"
mkdir -p "$BIN"
install -m 0755 "$HERE/safe-run" "$BIN/safe-run"
echo "Installed $BIN/safe-run"

if ! "$BIN/safe-run" true; then
  echo "WARNING: safe-run is installed but cannot set a memory limit on this computer." >&2
  echo "         Heavy runs must not be started here until that is fixed (systemd --user)." >&2
  exit 3
fi
echo "Checking that an oversized run is stopped (a \"Killed\" line below is expected)…"
if bash -c 'SAFE_RUN_MEM=100M "$1" python3 -c "x = bytearray(400 * 1024 * 1024)"' _ "$BIN/safe-run" >/dev/null 2>&1; then
  echo "WARNING: a 400 MB run under a 100 MB limit was NOT stopped." >&2
  exit 4
fi
echo "OK: a small run passes and an oversized run is stopped."
