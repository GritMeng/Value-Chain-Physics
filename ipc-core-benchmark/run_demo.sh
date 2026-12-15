#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

NO_BROWSER=0
if [[ "${1:-}" == "--no-browser" ]]; then
  NO_BROWSER=1
fi

if command -v g++ >/dev/null 2>&1 || command -v clang++ >/dev/null 2>&1; then
  ./compile_and_run.sh
else
  echo "[MODE B] No C++17 compiler found - running zero-dependency Python deterministic verifier..."
  if command -v python3 >/dev/null 2>&1; then
    python3 verifier/cross_validator.py
  elif command -v python >/dev/null 2>&1; then
    python verifier/cross_validator.py
  else
    echo "[INFO] Neither C++17 compiler nor Python found; opening standalone browser interactive sandbox directly."
  fi
fi

SANDBOX_HTML=""
if [[ -f "../demo/index.html" ]]; then
  SANDBOX_HTML="../demo/index.html"
elif [[ -f "demo/index.html" ]]; then
  SANDBOX_HTML="demo/index.html"
fi

if [[ "$NO_BROWSER" -eq 0 ]] && [[ -n "$SANDBOX_HTML" ]]; then
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$SANDBOX_HTML" >/dev/null 2>&1 || true
  elif command -v open >/dev/null 2>&1; then
    open "$SANDBOX_HTML" >/dev/null 2>&1 || true
  fi
fi
