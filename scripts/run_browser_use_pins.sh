#!/usr/bin/env bash
# Isolated browser-use 1.0.9 API check (M15).
# browser-use pins pillow==12.3.0 exactly, so `uv run --with Pillow==13.0.0`
# cannot resolve. Install into a throwaway venv and override to 13.0.0 for
# GHSA-5x8w-8jj5-q52h. UV_PYTHON selects the interpreter (CI sets the matrix).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORKDIR="${RUNNER_TEMP:-/tmp}/browser-use-pins-$$"
mkdir -p "$WORKDIR"
cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT
printf 'pillow==13.0.0\n' > "$WORKDIR/overrides.txt"
VENV="$WORKDIR/.venv"
if [ -n "${UV_PYTHON:-}" ]; then
  uv venv --python "$UV_PYTHON" "$VENV"
else
  uv venv "$VENV"
fi
uv pip install --python "$VENV" --overrides "$WORKDIR/overrides.txt" \
  'browser-use==1.0.9' 'pytest==9.2.0' 'pytest-asyncio==1.5.0'
"$VENV/bin/python" -c "import importlib.metadata as m; print('browser-use', m.version('browser-use')); print('pillow', m.version('pillow'))"
export M15_REQUIRE_BROWSER_USE="${M15_REQUIRE_BROWSER_USE:-1}"
export BROWSER_USE_NO_UPDATE_CHECK="${BROWSER_USE_NO_UPDATE_CHECK:-1}"
export ANONYMIZED_TELEMETRY="${ANONYMIZED_TELEMETRY:-false}"
"$VENV/bin/pytest" -q -rs -c "$ROOT/pytest.ini" \
  "$ROOT/examples/python/m15/test_browser_use_pins.py"
