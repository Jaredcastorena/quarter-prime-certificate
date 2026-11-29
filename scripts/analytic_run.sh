#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
work=$(mktemp -d ./analytic.build.XXXXXX)
trap 'rm -f -- "$work/program.mjs" "$work/reference.txt"; rmdir -- "$work"' EXIT
bend src/analytic.bend --verdict
bend src/analytic.bend -o "$work/program.mjs"
node reference/verify-quarter-analytic.js > "$work/reference.txt"
node scripts/analytic-run.mjs "$(realpath -- "$work/program.mjs")" "$(realpath -- "$work/reference.txt")"
